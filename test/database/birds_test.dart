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

  group('Birds Tests', () {
    test('Insère et récupère un oiseau avec tous ses champs', () async {
      await db.birdsDao.insertBird(const BirdsCompanion(
        id: Value(1),
        birdName: Value('Mésange bleue'),
        latinBirdName: Value('Cyanistes caeruleus'),
        rarity: Value('Commun'),
        habitat: Value('Forêts de feuillus'),
        funfact: Value('Seul oiseau européen à avoir un plumage bleu vif.'),
      ));

      final bird = await db.birdsDao.getBird(1);
      expect(bird?.birdName, 'Mésange bleue');
      expect(bird?.latinBirdName, 'Cyanistes caeruleus');
      expect(bird?.rarity, 'Commun');
      expect(bird?.habitat, 'Forêts de feuillus');
    });

    test('Insère un oiseau avec uniquement les champs obligatoires', () async {
      await db.birdsDao.insertBird(const BirdsCompanion(
        id: Value(2),
        birdName: Value('Geai des chênes'),
        latinBirdName: Value('Garrulus glandarius'),
      ));

      final bird = await db.birdsDao.getBird(2);
      expect(bird?.birdName, 'Geai des chênes');
      expect(bird?.rarity, isNull);
      expect(bird?.habitat, isNull);
    });

    test('getBird retourne null pour un ID inexistant', () async {
      final bird = await db.birdsDao.getBird(999);
      expect(bird, isNull);
    });

    test('Plusieurs oiseaux insérés sont tous récupérables', () async {
      await db.birdsDao.insertBird(const BirdsCompanion(
        id: Value(1), birdName: Value('Oiseau A'), latinBirdName: Value('Avis a'),
      ));
      await db.birdsDao.insertBird(const BirdsCompanion(
        id: Value(2), birdName: Value('Oiseau B'), latinBirdName: Value('Avis b'),
      ));

      expect(await db.birdsDao.getBird(1), isNotNull);
      expect(await db.birdsDao.getBird(2), isNotNull);
    });
  });
}
