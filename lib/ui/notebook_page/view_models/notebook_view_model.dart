import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/data/services/remote/observation_sync_service.dart';
import 'package:drift/drift.dart' as drift;

enum SyncStatus { idle, syncing, success, error }

class NotebookViewModel extends ChangeNotifier {
  final AppDatabase _database;

  NotebookViewModel(this._database);

  Observation? _selectedObservation;
  Observation? get selectedObservation => _selectedObservation;

  SyncStatus _syncStatus = SyncStatus.idle;
  SyncStatus get syncStatus => _syncStatus;

  SyncResult? _lastSyncResult;
  SyncResult? get lastSyncResult => _lastSyncResult;

  Stream<int> get unsyncedCountStream =>
      _database.observationsDao.watchUnsyncedCount();

  Future<void> sync(String token, int userId) async {
    if (_syncStatus == SyncStatus.syncing) return;
    _syncStatus = SyncStatus.syncing;
    notifyListeners();

    try {
      final service = ObservationSyncService(_database, token);
      _lastSyncResult = await service.syncAll(remoteUserId: userId);
      _syncStatus = _lastSyncResult!.failed > 0 ? SyncStatus.error : SyncStatus.success;
    } catch (e) {
      debugPrint('Erreur sync: $e');
      _syncStatus = SyncStatus.error;
    }

    notifyListeners();

    // Repasse en idle après 3 secondes pour réinitialiser l'icône
    await Future.delayed(const Duration(seconds: 3));
    _syncStatus = SyncStatus.idle;
    notifyListeners();
  }

  bool _isEditing = false;
  bool get isEditing => _isEditing;

  bool _isAscending = false;
  bool get isAscending => _isAscending;

  void toggleSortOrder() {
    _isAscending = !_isAscending;
    notifyListeners();
  }

  bool _isGridView = true;
  bool get isGridView => _isGridView;
  void toggleViewMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  void setEditing(bool value) {
    _isEditing = value;
    if (value && _selectedObservation != null) {
      _editNote = _selectedObservation!.note ?? '';
      _editSize = _selectedObservation!.size ?? 'Moyen';
      _editGender = _selectedObservation!.gender ?? 'Inconnu';
      _editCoordinate = _selectedObservation!.coordinate;
      _editLatitude = _selectedObservation!.latitude;
      _editLongitude = _selectedObservation!.longitude;
    }
    notifyListeners();
  }

  String _editNote = '';
  String get editNote => _editNote;
  void setEditNote(String value) {
    _editNote = value;
    notifyListeners();
  }

  String _editSize = 'Moyen';
  String get editSize => _editSize;
  void setEditSize(String value) {
    _editSize = value;
    notifyListeners();
  }

  String _editGender = 'Inconnu';
  String get editGender => _editGender;
  void setEditGender(String value) {
    _editGender = value;
    notifyListeners();
  }

  String _editCoordinate = '';
  String get editCoordinate => _editCoordinate;
  void setEditCoordinate(String value) {
    _editCoordinate = value;
    notifyListeners();
  }

  double? _editLatitude;
  double? get editLatitude => _editLatitude;
  void setEditLatitude(double? value) {
    _editLatitude = value;
    notifyListeners();
  }

  double? _editLongitude;
  double? get editLongitude => _editLongitude;
  void setEditLongitude(double? value) {
    _editLongitude = value;
    notifyListeners();
  }

  void selectObservation(Observation observation) {
    _selectedObservation = observation;
    _isEditing = false;
    notifyListeners();
  }

  void clearSelectedObservation() {
    _selectedObservation = null;
    _isEditing = false;
    notifyListeners();
  }

  Stream<Map<String, List<Observation>>> get groupedObservationsStream {
    return _database.observationsDao.watchAllObservations().map((observations) {
      return _groupObservations(observations);
    });
  }

  Map<String, List<Observation>> _groupObservations(List<Observation> observations) {
    List<Observation> sortedList = List.from(observations);
    if (_isAscending) {
      sortedList.sort((a, b) => a.date.compareTo(b.date));
    } else {
      sortedList.sort((a, b) => b.date.compareTo(a.date));
    }

    Map<String, List<Observation>> grouped = {};
    for (var obs in sortedList) {
      String dateKey = DateFormat('yyyy-MM-dd').format(obs.date);

      if (grouped[dateKey] == null) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(obs);
    }
    return grouped;
  }

  Future<bool> deleteObservation(int localId, {String? token, int? remoteId}) async {
    final obs = await _database.observationsDao.getObservation(localId);

    if (token != null && remoteId != null) {
      final service = ObservationSyncService(_database, token);
      final ok = await service.deleteRemote(remoteId);
      if (!ok) return false;
    }

    await _database.observationsDao.deleteObservation(localId);


    final localPath = obs?.media;
    if (localPath != null) {
      final file = File(localPath);
      if (await file.exists()) {
        await file.delete();
      }
    }

    if (_selectedObservation?.id == localId) {
      _selectedObservation = null;
      _isEditing = false;
    }
    notifyListeners();
    return true;
  }

  Future<bool> updateObservation({String? token}) async {
    if (_selectedObservation == null) return false;

    try {
      final companion = ObservationsCompanion(
        id: drift.Value(_selectedObservation!.id),
        note: drift.Value(_editNote),
        size: drift.Value(_editSize),
        gender: drift.Value(_editGender),
        coordinate: drift.Value(_editCoordinate),
        latitude: drift.Value(_editLatitude),
        longitude: drift.Value(_editLongitude),
      );

      await (_database.update(_database.observations)..where((t) => t.id.equals(_selectedObservation!.id))).write(companion);

      final remoteId = _selectedObservation!.remoteId;
      if (token != null && remoteId != null) {
        final service = ObservationSyncService(_database, token);
        await service.updateRemote(
          remoteId,
          note: _editNote,
          size: _editSize,
          gender: _editGender,
          latitude: _editLatitude,
          longitude: _editLongitude,
        );
      }

      final updatedObs = await _database.observationsDao.getObservation(_selectedObservation!.id);
      if (updatedObs != null) {
        _selectedObservation = updatedObs;
      }

      _isEditing = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Erreur lors de la mise à jour: $e");
      return false;
    }
  }
}
