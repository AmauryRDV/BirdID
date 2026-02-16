import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/bird_table.dart';


part 'birds_dao.g.dart';

@DriftAccessor(tables: [Birds])
class BirdsDao extends DatabaseAccessor<AppDatabase> with _$BirdsDaoMixin {
  BirdsDao(super.db);


  Future<int> insertBird(BirdsCompanion bird) =>
      into(birds).insert(bird);



  Future<void> insertBirdsBatch(List<BirdsCompanion> entries) async {
    await batch((batch) {
      batch.insertAll(birds, entries, mode: InsertMode.insertOrReplace);
    });
  }


  Future<Bird?> getBird(int id) =>
      (select(birds)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();

  Future<Bird?> getBirdByLatinName(String latinName) =>
      (select(birds)..where((tbl) => tbl.latinBirdName.equals(latinName))).getSingleOrNull();

  Future<List<Bird>> getAllBirds() =>
      (select(birds)..orderBy([(t) => OrderingTerm.asc(t.birdName)])).get();
}
