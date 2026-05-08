import 'package:flutter/material.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/data/services/local/daos/user_achievement_dao.dart';

class AchievementsViewModel extends ChangeNotifier {
  final AppDatabase _database;

  AchievementsViewModel(this._database);

  List<UserAchievementWithDefinition> _achievements = [];
  List<UserAchievementWithDefinition> get achievements => _achievements;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadAchievements() async {
    _isLoading = true;
    notifyListeners();

    try {
      // On utilise l'ID 0 pour l'utilisateur par défaut
      _achievements = await _database.userAchievementsDao.getUserAchievementsWithDefinitions(0);
    } catch (e) {
      debugPrint("Erreur lors du chargement des succès: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
