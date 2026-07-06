import 'dart:io';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/data/services/remote/observation_sync_service.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Dio _fakeDio({
  required int Function(RequestOptions options) statusCodeFor,
  required dynamic Function(RequestOptions options) dataFor,
}) {
  final dio = Dio(BaseOptions(validateStatus: (_) => true));
  dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    handler.resolve(Response(
      requestOptions: options,
      statusCode: statusCodeFor(options),
      data: dataFor(options),
    ));
  }));
  return dio;
}

void main() {
  late AppDatabase db;
  late Directory tempDir;
  late File imageFile;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.users).insert(
      UsersCompanion.insert(id: const Value(0), userName: 'DefaultUser'),
      mode: InsertMode.insertOrReplace,
    );
    await db.birdsDao.insertBird(const BirdsCompanion(
      id: Value(1),
      birdName: Value('Mésange bleue'),
      latinBirdName: Value('Cyanistes caeruleus'),
    ));

    tempDir = await Directory.systemTemp.createTemp('sync_test_');
    imageFile = File('${tempDir.path}/photo.jpg');
    await imageFile.writeAsBytes([0, 1, 2, 3]);
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  Future<int> insertUnsyncedObs({String? media}) =>
      db.observationsDao.insertObservation(
        ObservationsCompanion.insert(
          userId: 0,
          birdId: 1,
          birdName: 'Mésange bleue',
          latinBirdName: 'Cyanistes caeruleus',
          date: DateTime.now(),
          hour: DateTime.now(),
          coordinate: '',
          media: Value(media),
        ),
      );

  group('ObservationSyncService – syncAll', () {
    test('ignore les observations sans photo (skipped)', () async {
      await insertUnsyncedObs(media: null);
      final service = ObservationSyncService(db, 'token',
          dio: _fakeDio(statusCodeFor: (_) => 201, dataFor: (_) => {'id': 99}));

      final result = await service.syncAll();

      expect(result.skipped, 1);
      expect(result.succeeded, 0);
    });

    test('marque comme synchronisée une observation envoyée avec succès', () async {
      await insertUnsyncedObs(media: imageFile.path);
      final service = ObservationSyncService(db, 'token',
          dio: _fakeDio(statusCodeFor: (_) => 201, dataFor: (_) => {'id': 42}));

      final result = await service.syncAll();

      expect(result.succeeded, 1);
      expect(result.failed, 0);
      final obs = (await db.observationsDao.getUserObservations(0)).first;
      expect(obs.isSynced, true);
      expect(obs.remoteId, 42);
      expect(obs.clientId, isNotNull);
    });

    test('compte comme échec une réponse HTTP non 2xx', () async {
      await insertUnsyncedObs(media: imageFile.path);
      final service = ObservationSyncService(db, 'token',
          dio: _fakeDio(
              statusCodeFor: (_) => 400, dataFor: (_) => {'error': 'bad request'}));

      final result = await service.syncAll();

      expect(result.failed, 1);
      expect(result.succeeded, 0);
      final obs = (await db.observationsDao.getUserObservations(0)).first;
      expect(obs.isSynced, false);
    });
  });

  group('ObservationSyncService – pullAll', () {
    test('met à jour le profil local à partir des données distantes', () async {
      final service = ObservationSyncService(db, 'token',
          dio: _fakeDio(
            statusCodeFor: (_) => 200,
            dataFor: (options) {
              if (options.path == '/users/0') {
                return {'points': '120', 'notes': 'Bio', 'avatar': 'avatar_2'};
              }
              return <dynamic>[];
            },
          ));

      await service.pullAll(0);

      final user = await db.usersDao.getUser(0);
      expect(user?.points, 120);
      expect(user?.note, 'Bio');
    });

    test('insère les observations distantes absentes localement', () async {
      final service = ObservationSyncService(db, 'token',
          dio: _fakeDio(
            statusCodeFor: (_) => 200,
            dataFor: (options) {
              if (options.path == '/users/0') return {};
              if (options.path == '/users/0/observations') {
                return [
                  {
                    'id': 501,
                    'birdid': 1,
                    'birdname': 'Mésange bleue',
                    'date': '2026-05-10',
                    'time': '09:30:00',
                    'latitude': '48.85',
                    'longitude': '2.35',
                    'client_id': 'uuid-501',
                  }
                ];
              }
              return <dynamic>[];
            },
          ));

      await service.pullAll(0);

      final observations = await db.observationsDao.getUserObservations(0);
      expect(observations.length, 1);
      expect(observations.first.remoteId, 501);
      expect(observations.first.isSynced, true);
      expect(observations.first.clientId, 'uuid-501');
    });

    test('n\'insère pas en double une observation déjà connue par remoteId', () async {
      await db.observationsDao.insertIfAbsent(ObservationsCompanion.insert(
        userId: 0,
        birdId: 1,
        birdName: 'Mésange bleue',
        latinBirdName: 'Cyanistes caeruleus',
        date: DateTime.now(),
        hour: DateTime.now(),
        coordinate: '',
        remoteId: const Value(501),
        isSynced: const Value(true),
      ));

      final service = ObservationSyncService(db, 'token',
          dio: _fakeDio(
            statusCodeFor: (_) => 200,
            dataFor: (options) {
              if (options.path == '/users/0') return {};
              if (options.path == '/users/0/observations') {
                return [
                  {
                    'id': 501,
                    'birdid': 1,
                    'birdname': 'Mésange bleue',
                    'date': '2026-05-10',
                    'time': '09:30:00',
                  }
                ];
              }
              return <dynamic>[];
            },
          ));

      await service.pullAll(0);

      final observations = await db.observationsDao.getUserObservations(0);
      expect(observations.length, 1);
    });
  });

  group('ObservationSyncService – updateRemote / deleteRemote', () {
    test('updateRemote retourne true sur succès HTTP', () async {
      final service = ObservationSyncService(db, 'token',
          dio: _fakeDio(statusCodeFor: (_) => 200, dataFor: (_) => {}));

      final result = await service.updateRemote(42, note: 'maj');

      expect(result, true);
    });

    test('deleteRemote retourne false sur échec HTTP', () async {
      final service = ObservationSyncService(db, 'token',
          dio: _fakeDio(
              statusCodeFor: (_) => 404, dataFor: (_) => {'error': 'not found'}));

      final result = await service.deleteRemote(42);

      expect(result, false);
    });
  });
}
