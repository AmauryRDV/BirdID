import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/domain/models/achievement_type.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

class AchievementService {
  final AppDatabase _database;

  AchievementService(this._database);

  Future<void> updateAchievements(int userId) async {
    try {
      final achievementsWithDefs = await _database.userAchievementsDao.getUserAchievementsWithDefinitions(userId);

      print("--- MISE À JOUR DES SUCCÈS (User $userId) ---");

      for (final item in achievementsWithDefs) {
        final userAch = item.userAchievement;
        final def = item.achievement;

        if (userAch.unlocked) {
          print("✅ SUCCÈS DÉJÀ DÉBLOQUÉ : ${def.name}");
          continue;
        }

        int currentProgress = 0;

        switch (def.type) {
          case AchievementType.countTotal:
            currentProgress = await _database.observationsDao.countByUser(userId);
            break;
          case AchievementType.countUnique:
            currentProgress = await _database.observationsDao.countUniqueBirds(userId);
            break;
          case AchievementType.raritySpecific:
            final countRare = await _database.observationsDao.countByRarity(userId, 'Rare');
            final countVeryRare = await _database.observationsDao.countByRarity(userId, 'Très rare');
            currentProgress = countRare + countVeryRare;
            break;
          case AchievementType.locationBased:
            currentProgress = await _database.observationsDao.countUniqueLocations(userId);
            break;
        }

        print("📊 [${def.name}] Progrès : $currentProgress / ${def.target}");

        bool isUnlocked = currentProgress >= def.target;

        if (currentProgress != userAch.currentProgress || isUnlocked != userAch.unlocked) {
          await _database.userAchievementsDao.updateProgress(userAch.id, currentProgress, isUnlocked);
          
          if (isUnlocked) {
            print("✨ SUCCÈS DÉBLOQUÉ : ${def.name} (+${def.rewardPoints} points)");
            await _addPointsToUser(userId, def.rewardPoints);
          }
        }
      }
      print("------------------------------------------");
    } catch (e) {
      debugPrint("Erreur lors de la mise à jour des succès: $e");
    }
  }

  Future<void> addPointsForObservation(int userId, String? rarity) async {
    final points = _rarityPoints(rarity);
    if (points > 0) {
      await _addPointsToUser(userId, points);
      debugPrint("🪙 +$points pts pour rareté '$rarity'");
    }
  }

  int _rarityPoints(String? rarity) {
    switch (rarity) {
      case 'Très rare': return 50;
      case 'Rare': return 25;
      case 'Peu commun': return 10;
      default: return 5;
    }
  }

  Future<int> getUserPoints(int userId) async {
    final user = await _database.usersDao.getUser(userId);
    return user?.points ?? 0;
  }

  Future<void> _addPointsToUser(int userId, int points) async {
    await _database.usersDao.addPoints(userId, points);
  }
}
