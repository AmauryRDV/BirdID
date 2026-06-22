import 'package:drift/drift.dart';
import '../services/local/app_database.dart';

class ObservationRepository {
  final AppDatabase _appDatabase;

  ObservationRepository(this._appDatabase);

  Future<void> insertObservation(ObservationsCompanion companion) {
    return _appDatabase.observationsDao.insertObservation(companion);
  }

  Future<void> updateObservation(ObservationsCompanion companion) {
    return (_appDatabase.update(_appDatabase.observations)..where((t) => t.id.equals(companion.id.value))).write(companion);
  }

  Future<List<Observation>> getObservationsByOrder(bool asc) {
    return _appDatabase.observationsDao.getObservationsOrdered(ascending: asc);
  }


  Future<void> deleteObservation(int id) {
    return _appDatabase.observationsDao.deleteObservation(id);
  }
}
