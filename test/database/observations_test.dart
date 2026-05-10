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

  group('Observations Tests', () {
    test('Insert & get back observation', () async {
      final userId = await db.usersDao.insertUser(
          UsersCompanion.insert(
            userName: 'TestUserObs',
            points: const Value(0),
          ));
      
      await db.birdsDao.insertBird(
          const BirdsCompanion(
            id: Value(2),
            birdName: Value('ObsBird'),
            latinBirdName: Value('LatinObs'),
          ));

      final date = DateTime.now();
      final hour = DateTime.now();
      
      final observationId = await db.observationsDao.insertObservation(
        ObservationsCompanion.insert(
            userId: userId,
            birdId: 2,
            date: date,
            birdName: 'ObsBird',
            latinBirdName: 'LatinObs',
            hour: hour,
            coordinate: '48.85, 2.35'
        ),
      );
      final observation = await db.observationsDao.getObservation(observationId);

      expect(observation?.userId, userId);
      expect(observation?.birdId, 2);
      expect(observation?.birdName, 'ObsBird');
    });
  });
}
