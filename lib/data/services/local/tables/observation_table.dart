import 'package:drift/drift.dart';
import 'bird_table.dart';
import 'user_table.dart';

class Observations extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get birdId =>
      integer().named('bird_id').references(Birds, #id)();
  IntColumn get userId =>
      integer().named('user_id').references(Users, #id)();

  TextColumn get birdName => text().named('bird_name')();
  TextColumn get latinBirdName => text().named('latin_bird_name')();
  TextColumn get media => text().nullable()();
  TextColumn get mediaAudio => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get hour => dateTime()();
  TextColumn get coordinate => text()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get size => text().nullable()();
  TextColumn get gender => text().nullable()();

  BoolColumn get localisationConfidentiality => boolean().named('localisation_confidentiality').withDefault(const Constant(false))();
  BoolColumn get photoConfidentiality => boolean().named('photo_confidentiality').withDefault(const Constant(false))();

  // Synchro en ligne
  TextColumn get clientId => text().named('client_id').nullable()();
  IntColumn get remoteId => integer().named('remote_id').nullable()();
  BoolColumn get isSynced => boolean().named('is_synced').withDefault(const Constant(false))();
}
