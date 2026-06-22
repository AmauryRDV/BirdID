import 'package:drift/drift.dart';
import '../../../../domain/models/achievement_type.dart';

class Achievements extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get type => textEnum<AchievementType>()();
  IntColumn get target => integer()();
  IntColumn get rewardPoints => integer()();
}
