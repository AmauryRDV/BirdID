import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late NotebookViewModel vm;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    vm = NotebookViewModel(db);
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

  group('NotebookViewModel – état initial', () {
    test('isEditing est false par défaut', () {
      expect(vm.isEditing, false);
    });

    test('isGridView est true par défaut', () {
      expect(vm.isGridView, true);
    });

    test('isAscending est false par défaut', () {
      expect(vm.isAscending, false);
    });

    test('selectedObservation est null par défaut', () {
      expect(vm.selectedObservation, isNull);
    });

    test('syncStatus est idle par défaut', () {
      expect(vm.syncStatus, SyncStatus.idle);
    });
  });

  group('NotebookViewModel – sélection', () {
    test('selectObservation définit selectedObservation et remet isEditing à false', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);
      final obs = (await db.observationsDao.getObservation(obsId))!;

      vm.selectObservation(obs);

      expect(vm.selectedObservation?.id, obsId);
      expect(vm.isEditing, false);
    });

    test('selectObservation remplace une sélection précédente', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId1 = await insertObs(userId);
      final obsId2 = await insertObs(userId);
      final obs1 = (await db.observationsDao.getObservation(obsId1))!;
      final obs2 = (await db.observationsDao.getObservation(obsId2))!;

      vm.selectObservation(obs1);
      vm.selectObservation(obs2);

      expect(vm.selectedObservation?.id, obsId2);
    });

    test('clearSelectedObservation vide la sélection et sort du mode édition', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);
      final obs = (await db.observationsDao.getObservation(obsId))!;

      vm.selectObservation(obs);
      vm.setEditing(true);
      vm.clearSelectedObservation();

      expect(vm.selectedObservation, isNull);
      expect(vm.isEditing, false);
    });
  });

  group('NotebookViewModel – mode édition', () {
    late Observation obs;

    setUp(() async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);
      obs = (await db.observationsDao.getObservation(obsId))!;
      vm.selectObservation(obs);
    });

    test('setEditing(true) active le mode édition et initialise les champs', () {
      vm.setEditing(true);

      expect(vm.isEditing, true);
      expect(vm.editNote, obs.note ?? '');
      expect(vm.editSize, obs.size ?? 'Moyen');
      expect(vm.editGender, obs.gender ?? 'Inconnu');
    });

    test('setEditing(false) désactive le mode édition', () {
      vm.setEditing(true);
      vm.setEditing(false);

      expect(vm.isEditing, false);
    });

    test('setEditNote met à jour editNote', () {
      vm.setEditNote('Oiseau observé au bord du lac');
      expect(vm.editNote, 'Oiseau observé au bord du lac');
    });

    test('setEditSize met à jour editSize', () {
      vm.setEditSize('Grand');
      expect(vm.editSize, 'Grand');
    });

    test('setEditGender met à jour editGender', () {
      vm.setEditGender('Mâle');
      expect(vm.editGender, 'Mâle');
    });

    test('setEditCoordinate met à jour editCoordinate', () {
      vm.setEditCoordinate('48.85, 2.35');
      expect(vm.editCoordinate, '48.85, 2.35');
    });

    test('setEditLatitude et setEditLongitude mettent à jour les coordonnées', () {
      vm.setEditLatitude(48.85);
      vm.setEditLongitude(2.35);
      expect(vm.editLatitude, 48.85);
      expect(vm.editLongitude, 2.35);
    });
  });

  group('NotebookViewModel – tri et affichage', () {
    test('toggleSortOrder inverse isAscending', () {
      expect(vm.isAscending, false);
      vm.toggleSortOrder();
      expect(vm.isAscending, true);
      vm.toggleSortOrder();
      expect(vm.isAscending, false);
    });

    test('toggleViewMode inverse isGridView', () {
      expect(vm.isGridView, true);
      vm.toggleViewMode();
      expect(vm.isGridView, false);
      vm.toggleViewMode();
      expect(vm.isGridView, true);
    });
  });

  group('NotebookViewModel – suppression', () {
    test('deleteObservation (sans token) supprime l\'observation et retourne true', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);

      final result = await vm.deleteObservation(obsId);

      expect(result, true);
      expect(await db.observationsDao.getObservation(obsId), isNull);
    });

    test('deleteObservation vide selectedObservation si c\'est l\'obs sélectionnée', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);
      final obs = (await db.observationsDao.getObservation(obsId))!;

      vm.selectObservation(obs);
      vm.setEditing(true);
      await vm.deleteObservation(obsId);

      expect(vm.selectedObservation, isNull);
      expect(vm.isEditing, false);
    });

    test('deleteObservation laisse selectedObservation intact si ce n\'est pas la même', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId1 = await insertObs(userId);
      final obsId2 = await insertObs(userId);
      final obs1 = (await db.observationsDao.getObservation(obsId1))!;

      vm.selectObservation(obs1);
      await vm.deleteObservation(obsId2);

      expect(vm.selectedObservation?.id, obsId1);
    });
  });

  group('NotebookViewModel – mise à jour', () {
    test('updateObservation (sans token) persiste les modifications et retourne true', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);
      final obs = (await db.observationsDao.getObservation(obsId))!;

      vm.selectObservation(obs);
      vm.setEditing(true);
      vm.setEditNote('Nouvelle note');
      vm.setEditSize('Petit');
      vm.setEditGender('Femelle');

      final result = await vm.updateObservation();

      expect(result, true);
      expect(vm.isEditing, false);

      final updated = await db.observationsDao.getObservation(obsId);
      expect(updated?.note, 'Nouvelle note');
      expect(updated?.size, 'Petit');
      expect(updated?.gender, 'Femelle');
    });

    test('updateObservation met à jour selectedObservation après sauvegarde', () async {
      final userId = await insertUser();
      await insertBird();
      final obsId = await insertObs(userId);
      final obs = (await db.observationsDao.getObservation(obsId))!;

      vm.selectObservation(obs);
      vm.setEditNote('Note mise à jour');
      await vm.updateObservation();

      expect(vm.selectedObservation?.note, 'Note mise à jour');
    });

    test('updateObservation sans sélection retourne false', () async {
      final result = await vm.updateObservation();
      expect(result, false);
    });
  });
}
