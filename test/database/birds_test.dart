import 'package:birdid/data/services/local/app_database.dart';
import 'package:drift/drift.dart';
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
    test('Insert & get back the bird', () async {
      // L'ID est obligatoire dans Birds car il n'est pas auto-incrémenté
      final id = await db.birdsDao.insertBird(
          const BirdsCompanion(
            id: Value(1),
            birdName: Value('TestBird'),
            latinBirdName: Value('Testus Birdus'),
          ));
      final bird = await db.birdsDao.getBird(1);

      expect(bird?.birdName, 'TestBird');
      expect(bird?.id, 1);
    });
  });
}
