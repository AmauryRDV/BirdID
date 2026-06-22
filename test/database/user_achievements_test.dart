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

  group('UserAchievements Tests', () {
    test('Insert & get back user_achievement', () async {
      // Création des parents pour respecter les clés étrangères
      final userId = await db.usersDao.insertUser(
          UsersCompanion.insert(userName: 'AchievementUser'));
      
      final achId = await db.achievementsDao.insertAchievement(
          AchievementsCompanion.insert(
              name: 'Success',
              description: 'Desc',
              type: AchievementType.countUnique,
              target: 1,
              rewardPoints: 5));

      await db.userAchievementsDao.insertUserAchievement(
          UserAchievementsCompanion.insert(
              userId: userId,
              achievementId: achId,
              unlocked: const Value(true),
              currentProgress: const Value(1), // Nouveau champ ajouté
          ));

      final userAchievement = await db.userAchievementsDao.getUserAchievement(userId, achId);

      expect(userAchievement?.userId, userId);
      expect(userAchievement?.achievementId, achId);
      expect(userAchievement?.unlocked, true);
      expect(userAchievement?.currentProgress, 1);
    });
  });
}
