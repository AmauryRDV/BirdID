import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/observation_table.dart';
import '../tables/bird_table.dart';
import '../tables/user_table.dart';

part 'observations_dao.g.dart';

@DriftAccessor(tables: [Observations, Birds, Users])
class ObservationsDao extends DatabaseAccessor<AppDatabase>
    with _$ObservationsDaoMixin {
  ObservationsDao(super.db);

  Future<int> insertObservation(ObservationsCompanion obs) =>
      into(observations).insert(obs);

  Future<Observation?> getObservation(int id) =>
      (select(observations)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Stream<List<Observation>> watchAllObservations() {
    return (select(observations)
          ..orderBy([(t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc)]))
        .watch();
  }
  
  Future<List<Observation>> getAllObservations() {
    return (select(observations)
          ..orderBy([(t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc)]))
        .get();
  }

  Future<List<Observation>> getObservationsOrdered({required bool ascending}) {
    return (select(observations)
      ..orderBy([
            (t) => OrderingTerm(
            expression: t.date,
            mode: ascending ? OrderingMode.asc : OrderingMode.desc
        )
      ]))
        .get();
  }

  Future<List<Observation>> getUserObservations(int userId) =>
      (select(observations)..where((t) => t.userId.equals(userId)))
          .get();

  Future<int> countByUser(int userId) async {
    final query = selectOnly(observations)
      ..addColumns([observations.id.count()])
      ..where(observations.userId.equals(userId));

    final result = await query.getSingle();
    return result.read(observations.id.count()) ?? 0;
  }

  Future<int> countUniqueBirds(int userId) async {
    final query = selectOnly(observations)
      ..addColumns([observations.birdId])
      ..where(observations.userId.equals(userId))
      ..groupBy([observations.birdId]);

    final result = await query.get();
    return result.length;
  }

  Future<int> countByRarity(int userId, String rarity) async {
    final query = selectOnly(observations).join([
      innerJoin(birds, birds.id.equalsExp(observations.birdId)),
    ])
      ..addColumns([observations.id.count()])
      ..where(observations.userId.equals(userId) & birds.rarity.equals(rarity));

    final result = await query.getSingle();
    return result.read(observations.id.count()) ?? 0;
  }

  Future<int> countUniqueLocations(int userId) async {
    final query = selectOnly(observations)
      ..addColumns([observations.coordinate])
      ..where(observations.userId.equals(userId))
      ..groupBy([observations.coordinate]);

    final result = await query.get();
    return result.length;
  }

  Future<int> deleteObservation(int id) =>
      (delete(observations)..where((t) => t.id.equals(id))).go();

  Future<List<Observation>> getUnsyncedObservations() =>
      (select(observations)..where((t) => t.isSynced.equals(false))).get();

  Stream<int> watchUnsyncedCount() {
    final query = selectOnly(observations)
      ..addColumns([observations.id.count()])
      ..where(observations.isSynced.equals(false));
    return query.watchSingle().map((row) => row.read(observations.id.count()) ?? 0);
  }

  Future<void> markAsSynced(int localId, int remoteId, String clientId) =>
      (update(observations)..where((t) => t.id.equals(localId))).write(
        ObservationsCompanion(
          isSynced: const Value(true),
          remoteId: Value(remoteId),
          clientId: Value(clientId),
        ),
      );

  Future<void> saveClientId(int localId, String clientId) =>
      (update(observations)..where((t) => t.id.equals(localId))).write(
        ObservationsCompanion(clientId: Value(clientId)),
      );

  Future<Observation?> getByRemoteId(int remoteId) =>
      (select(observations)..where((t) => t.remoteId.equals(remoteId)))
          .getSingleOrNull();

  Future<void> insertIfAbsent(ObservationsCompanion obs) async {
    final remoteId = obs.remoteId.present ? obs.remoteId.value : null;
    if (remoteId != null) {
      final existing = await getByRemoteId(remoteId);
      if (existing != null) return;
    }
    await into(observations).insert(obs);
  }
}
