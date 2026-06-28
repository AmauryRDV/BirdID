import 'package:flutter/material.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/data/services/local/daos/user_achievement_dao.dart';

class AchievementsViewModel extends ChangeNotifier {
  final AppDatabase _database;

  AchievementsViewModel(this._database);

  List<UserAchievementWithDefinition> _achievements = [];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int get unlockedCount => _achievements.where((a) => a.userAchievement.unlocked).length;
  int get totalCount => _achievements.length;
  int get totalRewardPoints => _achievements
      .where((a) => a.userAchievement.unlocked)
      .fold(0, (sum, a) => sum + a.achievement.rewardPoints);
  int get lockedCount => totalCount - unlockedCount;

  List<UserAchievementWithDefinition> get unlockedAchievements {
    return _achievements.where((a) => a.userAchievement.unlocked).toList()
      ..sort((a, b) {
        final da = a.userAchievement.unlockDate;
        final db = b.userAchievement.unlockDate;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return db.compareTo(da);
      });
  }

  List<UserAchievementWithDefinition> get lockedAchievements {
    return _achievements.where((a) => !a.userAchievement.unlocked).toList()
      ..sort((a, b) {
        final pa = a.userAchievement.currentProgress / a.achievement.target;
        final pb = b.userAchievement.currentProgress / b.achievement.target;
        return pb.compareTo(pa);
      });
  }

  Future<void> loadAchievements() async {
    _isLoading = true;
    notifyListeners();
    try {
      _achievements = await _database.userAchievementsDao
          .getUserAchievementsWithDefinitions(0);
    } catch (e) {
      debugPrint('Erreur lors du chargement des succès: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
