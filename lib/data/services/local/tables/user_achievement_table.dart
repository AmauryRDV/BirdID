import 'package:drift/drift.dart';
import 'user_table.dart';
import 'achievement_table.dart';

class UserAchievements extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get userId => integer().named('user_id').references(Users, #id)();
  IntColumn get achievementId => integer().named('achievement_id').references(Achievements, #id)();

  IntColumn get currentProgress => integer().named('current_progress').withDefault(const Constant(0))();
  BoolColumn get unlocked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get unlockDate => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [{userId, achievementId}];
}
