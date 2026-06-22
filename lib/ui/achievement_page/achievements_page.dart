import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'view_models/achievements_view_model.dart';
import 'package:birdid/data/services/local/daos/user_achievement_dao.dart';
import 'package:birdid/core/app_colors.dart'; // Import de AppColors

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AchievementsViewModel>().loadAchievements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral, // Utilisation de votre palette
      appBar: AppBar(
        title: const Text(
          "MES SUCCÈS",
          style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold, letterSpacing: 1.2), // Utilisation de votre palette
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Consumer<AchievementsViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary)); // Utilisation de votre palette
          }

          if (viewModel.achievements.isEmpty) {
            return Center(
              child: Text("Aucun succès disponible pour le moment.", style: TextStyle(color: AppColors.neutralDark)), // Utilisation de votre palette
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: viewModel.achievements.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = viewModel.achievements[index];
              return _AchievementCard(item: item);
            },
          );
        },
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final UserAchievementWithDefinition item;

  const _AchievementCard({required this.item});

  // Fonction pour déterminer la couleur de la barre de progression
  Color _getProgressColor(double percent) {
    if (percent <= 0.20) {
      return AppColors.neutralDark; // Gris
    } else if (percent <= 0.70) {
      return AppColors.secondary; // Orange
    } else {
      return AppColors.primary; // Bleu
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAch = item.userAchievement;
    final def = item.achievement;
    final progress = userAch.currentProgress;
    final target = def.target;
    final percent = (progress / target).clamp(0.0, 1.0);
    final isUnlocked = userAch.unlocked;

    // Déterminer la couleur de la barre de progression basée sur le pourcentage
    final progressBarColor = _getProgressColor(percent);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icone avec état débloqué/bloqué
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isUnlocked ? AppColors.tertiaryLight.withOpacity(0.2) : AppColors.neutral, // Utilisation de votre palette
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUnlocked ? Icons.emoji_events : Icons.lock_outline,
              color: isUnlocked ? AppColors.tertiaryDark : AppColors.neutralDark, // Utilisation de votre palette
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          // Infos et Barre de progression
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      def.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked ? AppColors.primaryDark : AppColors.neutralDark, // Utilisation de votre palette
                      ),
                    ),
                    if (isUnlocked)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.tertiaryLight.withOpacity(0.2), // Utilisation de votre palette
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "GAGNÉ",
                          style: TextStyle(color: AppColors.tertiaryDark, fontSize: 10, fontWeight: FontWeight.bold), // Utilisation de votre palette
                        ),
                      ),
                  ],
                ),
                Text(
                  def.description,
                  style: TextStyle(fontSize: 12, color: AppColors.neutralDark), // Utilisation de votre palette
                ),
                const SizedBox(height: 12),
                // Barre de progression
                Stack(
                  children: [
                    Container(
                      height: 8,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.neutral.withOpacity(0.8), // Couleur de fond de la barre plus neutre
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: percent,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: progressBarColor, // Couleur dynamique selon le pourcentage
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    "${(percent * 100).toInt()}%", // Affichage du pourcentage
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: progressBarColor), // Couleur dynamique du texte
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}