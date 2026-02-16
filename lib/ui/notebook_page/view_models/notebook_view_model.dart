import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:birdid/data/services/local/app_database.dart';

class NotebookViewModel extends ChangeNotifier {
  final AppDatabase _database;

  NotebookViewModel(this._database);

  Observation? _selectedObservation;
  Observation? get selectedObservation => _selectedObservation;

  void selectObservation(Observation observation) {
    _selectedObservation = observation;
    notifyListeners();
  }

  void clearSelectedObservation() {
    _selectedObservation = null;
    notifyListeners();
  }

  Stream<Map<String, List<Observation>>> get groupedObservationsStream {
    return _database.observationsDao.watchAllObservations().map((observations) {
      return _groupObservations(observations);
    });
  }

  Map<String, List<Observation>> _groupObservations(List<Observation> observations) {
    Map<String, List<Observation>> grouped = {};
    for (var obs in observations) {
      String dateKey = DateFormat('dd/MM/yyyy').format(obs.date);

      if (grouped[dateKey] == null) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(obs);
    }
    return grouped;
  }
}