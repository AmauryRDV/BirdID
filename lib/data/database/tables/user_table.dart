import 'package:drift/drift.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userName => text().named('user_name').unique()();
  TextColumn get email => text().nullable()();
  TextColumn get password => text().nullable()();

  TextColumn get note => text().nullable()();

  IntColumn get points => integer().withDefault(const Constant(0))();
  TextColumn get avatar => text().nullable()();
}
