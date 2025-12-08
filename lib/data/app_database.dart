import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database/tables/user_table.dart';
import 'database/tables/bird_table.dart';
import 'database/tables/observation_table.dart';
import 'database/tables/achievement_table.dart';
import 'database/tables/user_achievement_table.dart';

import 'database/daos/users_dao.dart';
import 'database/daos/birds_dao.dart';
import 'database/daos/observations_dao.dart';
import 'database/daos/achievements_dao.dart';
import 'database/daos/user_achievement_dao.dart';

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

  //Constructeur pour test unitaire sur la base de donnée
  AppDatabase.forTesting(QueryExecutor connection) : super(connection);


  @override
  int get schemaVersion => 1;

}


LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'birdy.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
