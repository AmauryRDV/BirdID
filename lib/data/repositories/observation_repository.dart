import 'package:drift/drift.dart';
import '../services/local/app_database.dart';

class ObservationRepository {
  final AppDatabase _appDatabase;

  ObservationRepository(this._appDatabase);

  Future<void> insertObservation(ObservationsCompanion companion) {
    return _appDatabase.observationsDao.insertObservation(companion);
  }
}