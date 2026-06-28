import 'package:birdid/data/services/local/app_database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> insertUser() => db.usersDao.insertUser(
        UsersCompanion.insert(userName: 'TestUser', points: const Value(0)),
      );

  Future<void> insertBird() => db.birdsDao.insertBird(
        const BirdsCompanion(
          id: Value(1),
          birdName: Value('Mésange bleue'),
          latinBirdName: Value('Cyanistes caeruleus'),
          rarity: Value('Commun'),
        ),
      );

  Future<int> insertObs(int userId) {
    final now = DateTime.now();
    return db.observationsDao.insertObservation(
      ObservationsCompanion.insert(
        userId: userId,
        birdId: 1,
        birdName: 'Mésange bleue',
        latinBirdName: 'Cyanistes caeruleus',
        date: now,
        hour: now,
        coordinate: '48.85, 2.35',
      ),
    );
  }

  group('Observations Tests', () {
    test('Insère et récupère une observation', () async {
      final userId = await insertUser();
      await insertBird();

      final obsId = await insertObs(userId);
      final obs = await db.observationsDao.getObservation(obsId);

      expect(obs?.birdName, 'Mésange bleue');
      expect(obs?.latinBirdName, 'Cyanistes caeruleus');
      expect(obs?.userId, userId);
    });

    test('isSynced est false par défaut', () async {
      final userId = await insertUser();
      await insertBird();

      final obsId = await insertObs(userId);
      final obs = await db.observationsDao.getObservation(obsId);

      expect(obs?.isSynced, false);
      expect(obs?.clientId, isNull);
      expect(obs?.remoteId, isNull);
    });

    test('getUnsyncedObservations retourne les observations non synchronisées', () async {
      final userId = await insertUser();
      await insertBird();

      final obsId = await insertObs(userId);
      final unsynced = await db.observationsDao.getUnsyncedObservations();

      expect(unsynced.any((o) => o.id == obsId), true);
    });

    test('saveClientId persiste le clientId', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);

      const clientId = '550e8400-e29b-41d4-a716-446655440000';
      await db.observationsDao.saveClientId(obsId, clientId);

      final obs = await db.observationsDao.getObservation(obsId);
      expect(obs?.clientId, clientId);
      expect(obs?.isSynced, false);
    });

    test('markAsSynced marque l\'observation comme synchronisée', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);

      const clientId = '550e8400-e29b-41d4-a716-446655440000';
      await db.observationsDao.markAsSynced(obsId, 99, clientId);

      final obs = await db.observationsDao.getObservation(obsId);
      expect(obs?.isSynced, true);
      expect(obs?.remoteId, 99);
      expect(obs?.clientId, clientId);

      final unsynced = await db.observationsDao.getUnsyncedObservations();
      expect(unsynced.any((o) => o.id == obsId), false);
    });

    test('deleteObservation supprime l\'observation', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);

      await db.observationsDao.deleteObservation(obsId);

      final obs = await db.observationsDao.getObservation(obsId);
      expect(obs, isNull);
    });

    test('countByUser retourne le bon nombre', () async {
      final userId = await insertUser();
      await insertBird();

      await insertObs(userId);
      await insertObs(userId);
      await insertObs(userId);

      final count = await db.observationsDao.countByUser(userId);
      expect(count, 3);
    });

    test('watchUnsyncedCount émet 0 après markAsSynced', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);

      final countBefore = await db.observationsDao.watchUnsyncedCount().first;
      expect(countBefore, greaterThan(0));

      await db.observationsDao.markAsSynced(obsId, 1, 'uuid-test');

      final countAfter = await db.observationsDao.watchUnsyncedCount().first;
      expect(countAfter, 0);
    });
  });
}
