import 'dart:io';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../data/services/local/app_database.dart';
import '../../../data/repositories/observation_repository.dart';
import '../../../data/services/local/achievement_service.dart';
import '../../../utils/rank_utils.dart';

class ObservationCreationViewModel extends ChangeNotifier {
  final ObservationRepository _repository;
  final AchievementService _achievementService;

  ObservationCreationViewModel(this._repository, this._achievementService);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _rankUp;
  String? get rankUp => _rankUp;

  String _note = '';
  String get note => _note;
  void setNote(String value) {
    _note = value;
    notifyListeners();
  }

  String _location = '';
  String get location => _location;
  void setLocation(String value) {
    _location = value;
    notifyListeners();
  }

  double? _latitude;
  double? get latitude => _latitude;
  void setLatitude(double? value) {
    _latitude = value;
    notifyListeners();
  }

  double? _longitude;
  double? get longitude => _longitude;
  void setLongitude(double? value) {
    _longitude = value;
    notifyListeners();
  }

  String _selectedSize = 'Moyen';
  String get selectedSize => _selectedSize;
  void setSelectedSize(String value) {
    _selectedSize = value;
    notifyListeners();
  }

  String _selectedGender = 'Inconnu';
  String get selectedGender => _selectedGender;
  void setSelectedGender(String value) {
    _selectedGender = value;
    notifyListeners();
  }

  DateTime _selectedDate = DateTime.now();
  DateTime get selectedDate => _selectedDate;
  void setSelectedDate(DateTime value) {
    _selectedDate = value;
    notifyListeners();
  }

  TimeOfDay _selectedTime = TimeOfDay.now();
  TimeOfDay get selectedTime => _selectedTime;
  void setSelectedTime(TimeOfDay value) {
    _selectedTime = value;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clear() {
    _note = '';
    _location = '';
    _latitude = null;
    _longitude = null;
    _selectedSize = 'Moyen';
    _selectedGender = 'Inconnu';
    _selectedDate = DateTime.now();
    _selectedTime = TimeOfDay.now();
    notifyListeners();
  }

  Future<bool> saveObservation({
    required Map<String, dynamic> birdData,
    required String imageFilePath,
  }) async {
    _setLoading(true);
    try {
      String persistentPath;
      try {
        final dir = await getApplicationDocumentsDirectory();
        final ext = p.extension(imageFilePath);
        persistentPath = p.join(
          dir.path,
          'obs_${const Uuid().v4()}${ext.isEmpty ? '.jpg' : ext}',
        );
        await File(imageFilePath).copy(persistentPath);
      } catch (_) {
        persistentPath = imageFilePath;
      }

      final fullDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final companion = ObservationsCompanion(
        birdId: drift.Value(birdData['id']),
        userId: drift.Value(0),
        birdName: drift.Value(birdData['birdname']),
        latinBirdName: drift.Value(birdData['latinbirdname']),
        media: drift.Value(persistentPath),
        note: drift.Value(_note),
        date: drift.Value(_selectedDate),
        hour: drift.Value(fullDateTime),
        coordinate: drift.Value(_location),
        latitude: drift.Value(_latitude),
        longitude: drift.Value(_longitude),
        size: drift.Value(_selectedSize),
        gender: drift.Value(_selectedGender),
        clientId: drift.Value(const Uuid().v4()),
        isSynced: const drift.Value(false),
      );

      await _repository.insertObservation(companion);

      final ptsBefore = await _achievementService.getUserPoints(0);
      await _achievementService.addPointsForObservation(0, birdData['rarity']?.toString());
      await _achievementService.updateAchievements(0);
      final ptsAfter = await _achievementService.getUserPoints(0);

      _rankUp = RankUtils.checkRankUp(ptsBefore, ptsAfter);

      _setLoading(false);
      return true;
    } catch (e) {
      debugPrint("Erreur lors de la sauvegarde de l'observation: $e");
      _setLoading(false);
      return false;
    }
  }
}
