import 'package:drift/drift.dart';
import '../../app_database.dart';
import '../tables/user_achievement_table.dart';
import '../tables/achievement_table.dart';
import '../tables/user_table.dart';

part 'user_achievement_dao.g.dart';

@DriftAccessor(tables: [UserAchievements, Achievements, Users])
class UserAchievementsDao extends DatabaseAccessor<AppDatabase>
    with _$UserAchievementsDaoMixin {
  UserAchievementsDao(super.db);


  Future<void> unlock(int userId, int achievementId) async {
    await into(userAchievements).insert(
      UserAchievementsCompanion.insert(
        userId: userId,
        achievementId: achievementId,
        unlocked: const Value(true),
        unlockDate: Value(DateTime.now()),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }


  Future<bool> isUnlocked(int userId, int achievementId) async {
    final res = await (select(userAchievements)
      ..where((ua) =>
      ua.userId.equals(userId) &
      ua.achievementId.equals(achievementId) &
      ua.unlocked.equals(true)))
        .getSingleOrNull();

    return res != null;
  }


  Future<List<UserAchievement>> getUnlocked(int userId) =>
      (select(userAchievements)
        ..where((t) =>
        t.userId.equals(userId) & t.unlocked.equals(true)))
          .get();

  Future<dynamic> insertUserAchievement(UserAchievementsCompanion userAchievementsCompanion) async {
    return await into(userAchievements).insert(userAchievementsCompanion);
  }

  Future<dynamic> getUserAchievement(int userId, int achievementId) async {
    return await (select(userAchievements)
      ..where((t) =>
      t.userId.equals(userId) & t.achievementId.equals(achievementId)))
        .getSingleOrNull();
  }
}

