import 'package:drift/drift.dart';
import '../../app_database.dart';
import '../tables/achievement_table.dart';

part 'achievements_dao.g.dart';

@DriftAccessor(tables: [Achievements])
class AchievementsDao extends DatabaseAccessor<AppDatabase>
    with _$AchievementsDaoMixin {
  AchievementsDao(super.db);


  Future<int> insertAchievement(AchievementsCompanion entry) =>
      into(achievements).insert(entry);

  getAchievementById(int id) =>
      (select(achievements)..where((a) => a.id.equals(id))).getSingle();


  Future<List<Achievement>> getAllAchievements() =>
      select(achievements).get();


  Future<List<Achievement>> getByType(String type) =>
      (select(achievements)..where((a) => a.type.equals(type))).get();
}
