import 'package:birdid/data/repositories/bird_repository.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BirdRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = BirdRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertBird({
    required int id,
    required String name,
    required String latinName,
    String? rarity,
    String? funfact,
  }) =>
      db.birdsDao.insertBird(BirdsCompanion(
        id: Value(id),
        birdName: Value(name),
        latinBirdName: Value(latinName),
        rarity: Value(rarity),
        funfact: Value(funfact),
      ));

  group('BirdRepository – getBirdById', () {
    test('Retourne le BirdModel correspondant à un ID existant', () async {
      await insertBird(
        id: 1,
        name: 'Mésange bleue',
        latinName: 'Cyanistes caeruleus',
        rarity: 'Commun',
        funfact: 'Seul oiseau au plumage bleu vif en Europe.',
      );

      final bird = await repo.getBirdById(1);

      expect(bird, isNotNull);
      expect(bird!.id, 1);
      expect(bird.birdName, 'Mésange bleue');
      expect(bird.latinBirdName, 'Cyanistes caeruleus');
      expect(bird.rarity, 'Commun');
      expect(bird.funfact, 'Seul oiseau au plumage bleu vif en Europe.');
    });

    test('Retourne null pour un ID inexistant', () async {
      final bird = await repo.getBirdById(999);
      expect(bird, isNull);
    });

    test('Retourne null si la base est vide', () async {
      final bird = await repo.getBirdById(1);
      expect(bird, isNull);
    });

    test('Retourne le bon oiseau parmi plusieurs', () async {
      await insertBird(id: 1, name: 'Mésange bleue', latinName: 'Cyanistes caeruleus');
      await insertBird(id: 2, name: 'Rouge-gorge', latinName: 'Erithacus rubecula');

      final bird = await repo.getBirdById(2);

      expect(bird?.birdName, 'Rouge-gorge');
      expect(bird?.latinBirdName, 'Erithacus rubecula');
    });

    test('Les champs optionnels sont null quand non renseignés', () async {
      await insertBird(id: 1, name: 'Geai des chênes', latinName: 'Garrulus glandarius');

      final bird = await repo.getBirdById(1);

      expect(bird?.rarity, isNull);
      expect(bird?.funfact, isNull);
      expect(bird?.media, isNull);
    });
  });

  group('BirdRepository – getBirdByLatinName', () {
    test('Retourne le BirdModel correspondant au nom latin', () async {
      await insertBird(
        id: 1,
        name: 'Rouge-gorge',
        latinName: 'Erithacus rubecula',
        rarity: 'Commun',
      );

      final bird = await repo.getBirdByLatinName('Erithacus rubecula');

      expect(bird, isNotNull);
      expect(bird!.birdName, 'Rouge-gorge');
      expect(bird.latinBirdName, 'Erithacus rubecula');
    });

    test('Retourne null pour un nom latin inconnu', () async {
      await insertBird(id: 1, name: 'Mésange bleue', latinName: 'Cyanistes caeruleus');

      final bird = await repo.getBirdByLatinName('Passer domesticus');
      expect(bird, isNull);
    });

    test('Retourne null si la base est vide', () async {
      final bird = await repo.getBirdByLatinName('Erithacus rubecula');
      expect(bird, isNull);
    });

    test('Retourne le bon oiseau parmi plusieurs par nom latin', () async {
      await insertBird(id: 1, name: 'Mésange bleue', latinName: 'Cyanistes caeruleus');
      await insertBird(id: 2, name: 'Hirondelle rustique', latinName: 'Hirundo rustica');

      final bird = await repo.getBirdByLatinName('Hirundo rustica');

      expect(bird?.birdName, 'Hirondelle rustique');
      expect(bird?.id, 2);
    });
  });
}
