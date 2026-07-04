import 'dart:math';
import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/user_achievement_table.dart';
import '../tables/achievement_table.dart';

part 'user_achievement_dao.g.dart';

class UserAchievementWithDefinition {
  final UserAchievement userAchievement;
  final Achievement achievement;

  UserAchievementWithDefinition(this.userAchievement, this.achievement);
}

@DriftAccessor(tables: [UserAchievements, Achievements])
class UserAchievementsDao extends DatabaseAccessor<AppDatabase>
    with _$UserAchievementsDaoMixin {
  UserAchievementsDao(super.db);

  Future<int> insertUserAchievement(UserAchievementsCompanion entity) =>
      into(userAchievements).insert(entity, mode: InsertMode.insertOrIgnore);

  Future<UserAchievement?> getUserAchievement(int userId, int achId) =>
      (select(userAchievements)..where((t) => t.userId.equals(userId) & t.achievementId.equals(achId)))
          .getSingleOrNull();

  Future<List<UserAchievementWithDefinition>> getUserAchievementsWithDefinitions(int userId) async {
    final query = select(userAchievements).join([
      innerJoin(achievements, achievements.id.equalsExp(userAchievements.achievementId)),
    ])..where(userAchievements.userId.equals(userId));

    final rows = await query.get();
    return rows.map((row) {
      return UserAchievementWithDefinition(
        row.readTable(userAchievements),
        row.readTable(achievements),
      );
    }).toList();
  }

  Future<void> updateProgress(int id, int progress, bool isUnlocked) async {
    await (update(userAchievements)..where((t) => t.id.equals(id))).write(
      UserAchievementsCompanion(
        currentProgress: Value(progress),
        unlocked: Value(isUnlocked),
        unlockDate: Value(isUnlocked ? DateTime.now() : null),
      ),
    );
  }

  Future<void> mergeFromRemote(
    int userId,
    int achievementId, {
    required int remoteProgress,
    required bool remoteUnlocked,
    DateTime? remoteUnlockDate,
  }) async {
    final existing = await getUserAchievement(userId, achievementId);

    if (existing == null) {
      await into(userAchievements).insert(
        UserAchievementsCompanion.insert(
          userId: userId,
          achievementId: achievementId,
          currentProgress: Value(remoteProgress),
          unlocked: Value(remoteUnlocked),
          unlockDate: Value(remoteUnlockDate),
        ),
        mode: InsertMode.insertOrIgnore,
      );
      return;
    }

    final mergedProgress = max(existing.currentProgress, remoteProgress);
    final mergedUnlocked = existing.unlocked || remoteUnlocked;
    final mergedUnlockDate = existing.unlockDate ?? remoteUnlockDate;

    if (mergedProgress == existing.currentProgress &&
        mergedUnlocked == existing.unlocked &&
        mergedUnlockDate == existing.unlockDate) {
      return;
    }

    await (update(userAchievements)..where((t) => t.id.equals(existing.id))).write(
      UserAchievementsCompanion(
        currentProgress: Value(mergedProgress),
        unlocked: Value(mergedUnlocked),
        unlockDate: Value(mergedUnlockDate),
      ),
    );
  }
}
