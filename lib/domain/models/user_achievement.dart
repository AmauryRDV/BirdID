class UserAchievement {
  final int id;
  final int userId;
  final int achievementId;
  final int currentProgress;
  final bool unlocked;
  final DateTime? unlockDate;

  UserAchievement({
    required this.id,
    required this.userId,
    required this.achievementId,
    required this.currentProgress,
    required this.unlocked,
    this.unlockDate,
  });
}
