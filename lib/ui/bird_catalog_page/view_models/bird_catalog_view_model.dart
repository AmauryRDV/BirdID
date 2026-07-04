import 'package:flutter/material.dart';
import 'package:birdid/data/services/local/app_database.dart';

class BirdCatalogViewModel extends ChangeNotifier {
  final AppDatabase _database;

  BirdCatalogViewModel(this._database);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Bird> _allBirds = [];
  Map<int, Observation> _latestByBirdId = {};

  int get totalCount => _allBirds.length;
  int get seenCount => _latestByBirdId.length;
  int get unseenCount => totalCount - seenCount;

  List<Bird> get seenBirds {
    final list = _allBirds.where((b) => _latestByBirdId.containsKey(b.id)).toList();
    list.sort((a, b) => a.birdName.compareTo(b.birdName));
    return list;
  }

  List<Bird> get unseenBirds {
    final list = _allBirds.where((b) => !_latestByBirdId.containsKey(b.id)).toList();
    list.sort((a, b) => a.birdName.compareTo(b.birdName));
    return list;
  }

  String? mediaFor(int birdId) => _latestByBirdId[birdId]?.media;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final birds = await _database.birdsDao.getAllBirds();
      final observations = await _database.observationsDao.getUserObservations(0);
      observations.sort((a, b) => b.date.compareTo(a.date));

      final latest = <int, Observation>{};
      for (final obs in observations) {
        latest.putIfAbsent(obs.birdId, () => obs);
      }

      _allBirds = birds;
      _latestByBirdId = latest;
    } catch (e) {
      debugPrint('Erreur lors du chargement du catalogue d\'oiseaux: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
