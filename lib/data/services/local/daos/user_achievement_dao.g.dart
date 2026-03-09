// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_achievement_dao.dart';

// ignore_for_file: type=lint
mixin _$UserAchievementsDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $AchievementsTable get achievements => attachedDatabase.achievements;
  $UserAchievementsTable get userAchievements =>
      attachedDatabase.userAchievements;
  UserAchievementsDaoManager get managers => UserAchievementsDaoManager(this);
}

class UserAchievementsDaoManager {
  final _$UserAchievementsDaoMixin _db;
  UserAchievementsDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$AchievementsTableTableManager get achievements =>
      $$AchievementsTableTableManager(_db.attachedDatabase, _db.achievements);
  $$UserAchievementsTableTableManager get userAchievements =>
      $$UserAchievementsTableTableManager(
        _db.attachedDatabase,
        _db.userAchievements,
      );
}
