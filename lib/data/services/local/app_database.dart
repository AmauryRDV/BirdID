import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../domain/models/achievement_type.dart';
import 'tables/user_table.dart';
import 'tables/bird_table.dart';
import 'tables/observation_table.dart';
import 'tables/achievement_table.dart';
import 'tables/user_achievement_table.dart';

import 'daos/users_dao.dart';
import 'daos/birds_dao.dart';
import 'daos/observations_dao.dart';
import 'daos/achievements_dao.dart';
import 'daos/user_achievement_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Birds,
    Observations,
    Achievements,
    UserAchievements,
  ],
  daos: [
    UsersDao,
    BirdsDao,
    ObservationsDao,
    AchievementsDao,
    UserAchievementsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(QueryExecutor connection) : super(connection);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(observations, observations.clientId);
        await m.addColumn(observations, observations.remoteId);
        await m.addColumn(observations, observations.isSynced);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'birdy.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}