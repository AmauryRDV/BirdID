import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/map_page/view_models/map_view_model.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  late AppDatabase db;
  late MapViewModel vm;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    vm = MapViewModel(db);
    // Reproduit le comportement du DatabaseSeeder : l'app suppose toujours que user 0 existe.
    await db.into(db.users).insert(
      UsersCompanion.insert(id: const Value(0), userName: 'DefaultUser'),
      mode: InsertMode.insertOrReplace,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertObs({
    int birdId = 1,
    double? latitude,
    double? longitude,
  }) async {
    await db.into(db.birds).insert(
      BirdsCompanion(
        id: Value(birdId),
        birdName: Value('Oiseau $birdId'),
        latinBirdName: Value('Avis $birdId'),
      ),
      mode: InsertMode.insertOrReplace,
    );
    await db.observationsDao.insertObservation(
      ObservationsCompanion.insert(
        userId: 0,
        birdId: birdId,
        birdName: 'Oiseau $birdId',
        latinBirdName: 'Avis $birdId',
        date: DateTime.now(),
        hour: DateTime.now(),
        coordinate: '',
        latitude: Value(latitude),
        longitude: Value(longitude),
      ),
    );
  }

  group('MapViewModel – état initial', () {
    test('markers est vide avant chargement', () {
      expect(vm.markers, isEmpty);
    });

    test('observationCount est 0 avant chargement', () {
      expect(vm.observationCount, 0);
    });

    test('isLoading est false avant chargement', () {
      expect(vm.isLoading, false);
    });

    test('selectedPosition est null par défaut', () {
      expect(vm.selectedPosition, isNull);
    });
  });

  group('MapViewModel – loadObservations', () {
    test('ne crée un marqueur que pour les observations géolocalisées', () async {
      await insertObs(birdId: 1, latitude: 48.85, longitude: 2.35);
      await insertObs(birdId: 2); // pas de coordonnées

      await vm.loadObservations((obs, pos) {});

      expect(vm.observationCount, 1);
      expect(vm.markers.length, 1);
    });

    test('observationCount correspond au nombre d\'observations géolocalisées', () async {
      await insertObs(birdId: 1, latitude: 48.85, longitude: 2.35);
      await insertObs(birdId: 2, latitude: 45.75, longitude: 4.85);
      await insertObs(birdId: 3, latitude: 43.30, longitude: 5.37);

      await vm.loadObservations((obs, pos) {});

      expect(vm.observationCount, 3);
    });

    test('isLoading est false une fois le chargement terminé', () async {
      await vm.loadObservations((obs, pos) {});
      expect(vm.isLoading, false);
    });
  });

  group('MapViewModel – setSelectionMarker', () {
    test('définit selectedPosition et remplace les marqueurs par un marqueur unique', () async {
      await insertObs(birdId: 1, latitude: 48.85, longitude: 2.35);
      await vm.loadObservations((obs, pos) {});
      expect(vm.markers.length, 1);

      const point = LatLng(45.75, 4.85);
      vm.setSelectionMarker(point);

      expect(vm.selectedPosition, point);
      expect(vm.markers.length, 1);
    });
  });
}
