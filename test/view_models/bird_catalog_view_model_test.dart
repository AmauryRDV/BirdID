import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/bird_catalog_page/view_models/bird_catalog_view_model.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BirdCatalogViewModel vm;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    vm = BirdCatalogViewModel(db);
    // Reproduit le comportement du DatabaseSeeder : l'app suppose toujours que user 0 existe.
    await db.into(db.users).insert(
      UsersCompanion.insert(id: const Value(0), userName: 'DefaultUser'),
      mode: InsertMode.insertOrReplace,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertBird(int id, String name, {String latin = ''}) =>
      db.birdsDao.insertBird(BirdsCompanion(
        id: Value(id),
        birdName: Value(name),
        latinBirdName: Value(latin.isEmpty ? 'Avis $id' : latin),
      ));

  Future<void> insertObs(int birdId, String birdName, DateTime date,
          {String? media}) =>
      db.observationsDao.insertObservation(
        ObservationsCompanion.insert(
          userId: 0,
          birdId: birdId,
          birdName: birdName,
          latinBirdName: 'Avis $birdId',
          date: date,
          hour: date,
          coordinate: '',
          media: Value(media),
        ),
      );

  group('BirdCatalogViewModel – état initial', () {
    test('totalCount, seenCount et unseenCount sont 0 avant chargement', () {
      expect(vm.totalCount, 0);
      expect(vm.seenCount, 0);
      expect(vm.unseenCount, 0);
    });

    test('isLoading est false avant tout chargement', () {
      expect(vm.isLoading, false);
    });
  });

  group('BirdCatalogViewModel – après load', () {
    test('totalCount correspond au nombre total d\'oiseaux du catalogue', () async {
      await insertBird(1, 'Mésange bleue');
      await insertBird(2, 'Rouge-gorge');
      await insertBird(3, 'Pie bavarde');

      await vm.load();

      expect(vm.totalCount, 3);
    });

    test('seenCount ne compte que les oiseaux avec au moins une observation', () async {
      await insertBird(1, 'Mésange bleue');
      await insertBird(2, 'Rouge-gorge');
      await insertBird(3, 'Pie bavarde');
      await insertObs(1, 'Mésange bleue', DateTime.now());

      await vm.load();

      expect(vm.seenCount, 1);
      expect(vm.unseenCount, 2);
    });

    test('seenBirds et unseenBirds partitionnent correctement le catalogue', () async {
      await insertBird(1, 'Mésange bleue');
      await insertBird(2, 'Rouge-gorge');
      await insertObs(1, 'Mésange bleue', DateTime.now());

      await vm.load();

      expect(vm.seenBirds.map((b) => b.id), [1]);
      expect(vm.unseenBirds.map((b) => b.id), [2]);
    });

    test('seenBirds et unseenBirds sont triés par ordre alphabétique', () async {
      await insertBird(1, 'Rouge-gorge');
      await insertBird(2, 'Aigle royal');
      await insertObs(1, 'Rouge-gorge', DateTime.now());
      await insertObs(2, 'Aigle royal', DateTime.now());

      await vm.load();

      expect(vm.seenBirds.map((b) => b.birdName), ['Aigle royal', 'Rouge-gorge']);
    });

    test('mediaFor retourne le média de l\'observation la plus récente pour un oiseau', () async {
      await insertBird(1, 'Mésange bleue');
      await insertObs(1, 'Mésange bleue', DateTime(2026, 1, 1), media: 'old.jpg');
      await insertObs(1, 'Mésange bleue', DateTime(2026, 6, 1), media: 'new.jpg');

      await vm.load();

      expect(vm.mediaFor(1), 'new.jpg');
    });

    test('mediaFor retourne null pour un oiseau non observé', () async {
      await insertBird(1, 'Mésange bleue');

      await vm.load();

      expect(vm.mediaFor(1), isNull);
    });

    test('isLoading est false une fois le chargement terminé', () async {
      await vm.load();
      expect(vm.isLoading, false);
    });
  });
}
