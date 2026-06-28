import 'achievement_type.dart';

class Achievement {
  final int id;
  final String name;
  final String description;
  final AchievementType type;
  final int target;
  final int rewardPoints;

  Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.target,
    required this.rewardPoints,
  });
}
