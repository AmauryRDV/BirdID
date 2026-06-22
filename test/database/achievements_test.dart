import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/domain/models/achievement_type.dart';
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

  group('Achievements Tests', () {
    test('Insert & get back the achievement', () async {
      final id = await db.achievementsDao.insertAchievement(
          AchievementsCompanion.insert(
              name: 'Le collector',
              description: 'Un badge de test',
              type: AchievementType.countTotal,
              target: 5,
              rewardPoints: 10));
      final achievement = await db.achievementsDao.getAchievementById(id);

      expect(achievement?.name, 'Le collector');
      expect(achievement?.type, AchievementType.countTotal);
      expect(achievement?.target, 5);
    });
  });
}
