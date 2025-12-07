import 'package:drift/drift.dart';

class Birds extends Table {
  IntColumn get id => integer()();

  TextColumn get birdName => text().named('bird_name')();
  TextColumn get latinBirdName => text().named('latin_bird_name')();

  TextColumn get media => text().nullable()();

  TextColumn get funfact => text().nullable()();
  TextColumn get rarity => text().nullable()();

  TextColumn get habitat => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
