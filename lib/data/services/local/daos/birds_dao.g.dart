// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'birds_dao.dart';

// ignore_for_file: type=lint
mixin _$BirdsDaoMixin on DatabaseAccessor<AppDatabase> {
  $BirdsTable get birds => attachedDatabase.birds;
  BirdsDaoManager get managers => BirdsDaoManager(this);
}

class BirdsDaoManager {
  final _$BirdsDaoMixin _db;
  BirdsDaoManager(this._db);
  $$BirdsTableTableManager get birds =>
      $$BirdsTableTableManager(_db.attachedDatabase, _db.birds);
}
