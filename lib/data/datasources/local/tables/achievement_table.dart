import 'package:drift/drift.dart';

class Achievements extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get type => text()();
  IntColumn get target => integer()();
  IntColumn get rewardPoints => integer()();
}
