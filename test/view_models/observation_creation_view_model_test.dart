import 'package:birdid/data/repositories/observation_repository.dart';
import 'package:birdid/data/services/local/achievement_service.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/observation_creation_page/view_models/observation_creation_model.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ObservationCreationViewModel vm;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    // Reproduit le comportement du DatabaseSeeder : l'app suppose toujours que user 0 existe.
    await db.into(db.users).insert(
      UsersCompanion.insert(id: const Value(0), userName: 'DefaultUser'),
      mode: InsertMode.insertOrReplace,
    );
    await db.birdsDao.insertBird(const BirdsCompanion(
      id: Value(1),
      birdName: Value('Mésange bleue'),
      latinBirdName: Value('Cyanistes caeruleus'),
    ));
    vm = ObservationCreationViewModel(
      ObservationRepository(db),
      AchievementService(db),
    );
  });

  tearDown(() async {
    await db.close();
  });

  final birdData = {
    'id': 1,
    'birdname': 'Mésange bleue',
    'latinbirdname': 'Cyanistes caeruleus',
    'rarity': 'Commun',
  };

  group('ObservationCreationViewModel – état initial', () {
    test('note, location sont vides par défaut', () {
      expect(vm.note, '');
      expect(vm.location, '');
    });

    test('selectedSize est Moyen et selectedGender est Inconnu par défaut', () {
      expect(vm.selectedSize, 'Moyen');
      expect(vm.selectedGender, 'Inconnu');
    });

    test('isLoading est false et rankUp est null par défaut', () {
      expect(vm.isLoading, false);
      expect(vm.rankUp, isNull);
    });
  });

  group('ObservationCreationViewModel – setters', () {
    test('setNote met à jour note', () {
      vm.setNote('Vu près de la mangeoire');
      expect(vm.note, 'Vu près de la mangeoire');
    });

    test('setSelectedSize et setSelectedGender mettent à jour leurs valeurs', () {
      vm.setSelectedSize('Petit');
      vm.setSelectedGender('Mâle');
      expect(vm.selectedSize, 'Petit');
      expect(vm.selectedGender, 'Mâle');
    });

    test('setLatitude et setLongitude mettent à jour les coordonnées', () {
      vm.setLatitude(48.85);
      vm.setLongitude(2.35);
      expect(vm.latitude, 48.85);
      expect(vm.longitude, 2.35);
    });

    test('clear réinitialise tous les champs modifiables', () {
      vm.setNote('note');
      vm.setLocation('Paris');
      vm.setLatitude(1.0);
      vm.setLongitude(2.0);
      vm.setSelectedSize('Grand');
      vm.setSelectedGender('Femelle');

      vm.clear();

      expect(vm.note, '');
      expect(vm.location, '');
      expect(vm.latitude, isNull);
      expect(vm.longitude, isNull);
      expect(vm.selectedSize, 'Moyen');
      expect(vm.selectedGender, 'Inconnu');
    });
  });

  group('ObservationCreationViewModel – saveObservation', () {
    test('insère l\'observation en base et retourne true', () async {
      vm.setNote('Belle observation');
      vm.setSelectedSize('Petit');

      final result = await vm.saveObservation(
        birdData: birdData,
        imageFilePath: '/tmp/photo.jpg',
      );

      expect(result, true);
      final observations = await db.observationsDao.getUserObservations(0);
      expect(observations.length, 1);
      expect(observations.first.birdName, 'Mésange bleue');
      expect(observations.first.note, 'Belle observation');
      expect(observations.first.size, 'Petit');
      expect(observations.first.isSynced, false);
    });

    test('isLoading revient à false après la sauvegarde', () async {
      await vm.saveObservation(birdData: birdData, imageFilePath: '/tmp/photo.jpg');
      expect(vm.isLoading, false);
    });

    test('crédite les points correspondant à la rareté de l\'oiseau', () async {
      final rareBird = {...birdData, 'rarity': 'Rare'};

      await vm.saveObservation(birdData: rareBird, imageFilePath: '/tmp/photo.jpg');

      final user = await db.usersDao.getUser(0);
      expect(user?.points, 25);
    });

    test('rankUp est défini quand l\'utilisateur change de palier', () async {
      final rareBird = {...birdData, 'rarity': 'Très rare'}; // +50 pts

      await vm.saveObservation(birdData: rareBird, imageFilePath: '/tmp/photo.jpg');

      // 0 -> 50 pts : passage de Novice à Observateur.
      expect(vm.rankUp, 'Observateur');
    });

    test('rankUp reste null si le palier ne change pas', () async {
      await db.usersDao.updateUser(
        (await db.usersDao.getUser(0))!.copyWith(points: 1000),
      );
      final commonBird = {...birdData, 'rarity': 'Commun'};

      await vm.saveObservation(birdData: commonBird, imageFilePath: '/tmp/photo.jpg');

      expect(vm.rankUp, isNull);
    });
  });
}
