import 'package:birdid/data/services/local/daos/user_achievement_dao.dart';
import 'package:birdid/domain/models/achievement_type.dart';
import 'package:birdid/ui/achievement_page/view_models/achievements_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
    return Consumer<AchievementsViewModel>(
      builder: (context, vm, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF2F4F8),
          body: vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _buildHeader(vm)),

                    if (vm.unlockedCount > 0) ...[
                      SliverToBoxAdapter(
                          child: _sectionLabel('DÉBLOQUÉS', vm.unlockedCount)),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _AchievementCard(
                                  item: vm.unlockedAchievements[i]),
                            ),
                            childCount: vm.unlockedAchievements.length,
                          ),
                        ),
                      ),
                    ],

                    if (vm.lockedCount > 0) ...[
                      SliverToBoxAdapter(
                          child: _sectionLabel('À DÉBLOQUER', vm.lockedCount)),
                      SliverPadding(
                        padding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child:
                                  _AchievementCard(item: vm.lockedAchievements[i]),
                            ),
                            childCount: vm.lockedAchievements.length,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  Widget _buildHeader(AchievementsViewModel vm) {
    final progress =
        vm.totalCount > 0 ? vm.unlockedCount / vm.totalCount : 0.0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade900, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(height: 12),
              const Text(
                'Mes Succès',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                '${vm.unlockedCount} / ${vm.totalCount} débloqués  ·  +${vm.totalRewardPoints} pts gagnés',
                style: TextStyle(
                    fontSize: 13, color: Colors.white.withOpacity(0.8)),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: progress),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOut,
                  builder: (_, v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 6,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor:
                        const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade500,
                letterSpacing: 1.2),
          ),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Card ─────────────────────────────────────────────────────────────────────

class _AchievementCard extends StatelessWidget {
  final UserAchievementWithDefinition item;

  const _AchievementCard({required this.item});

  static const Map<AchievementType, IconData> _typeIcons = {
    AchievementType.countTotal: Icons.assignment_outlined,
    AchievementType.countUnique: Icons.grid_view_outlined,
    AchievementType.raritySpecific: Icons.diamond_outlined,
    AchievementType.locationBased: Icons.place_outlined,
  };

  static const Map<AchievementType, Color> _typeColors = {
    AchievementType.countTotal: Color(0xFF1565C0),
    AchievementType.countUnique: Color(0xFF00695C),
    AchievementType.raritySpecific: Color(0xFF6A1B9A),
    AchievementType.locationBased: Color(0xFF2E7D32),
  };

  (String, Color) _tier(int pts) {
    if (pts <= 100) return ('Bronze', const Color(0xFFAD6F3B));
    if (pts <= 350) return ('Argent', const Color(0xFF757575));
    return ('Or', const Color(0xFFF9A825));
  }

  String _formatDate(DateTime d) {
    const m = [
      'jan', 'fév', 'mar', 'avr', 'mai', 'juin',
      'juil', 'août', 'sep', 'oct', 'nov', 'déc'
    ];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final userAch = item.userAchievement;
    final def = item.achievement;
    final progress = userAch.currentProgress.clamp(0, def.target);
    final percent = (progress / def.target).clamp(0.0, 1.0);
    final isUnlocked = userAch.unlocked;
    final typeColor =
        _typeColors[def.type] ?? const Color(0xFF1565C0);
    final icon = _typeIcons[def.type] ?? Icons.star_outline;
    final (tierName, tierColor) = _tier(def.rewardPoints);

    final semanticLabel = isUnlocked
        ? 'Succès débloqué : ${def.name}. ${def.description}. +${def.rewardPoints} points gagnés.'
        : 'Succès verrouillé : ${def.name}. ${def.description}. Progression : $progress sur ${def.target}.';

    return Semantics(
      label: semanticLabel,
      child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: isUnlocked
            ? const Border(
                left: BorderSide(color: Color(0xFFF9A825), width: 3))
            : null,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icône type
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isUnlocked
                    ? typeColor.withOpacity(0.12)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isUnlocked ? icon : Icons.lock_outline,
                color: isUnlocked ? typeColor : Colors.grey.shade400,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // Contenu
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          def.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isUnlocked
                                ? Colors.black87
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                      // Badge tier
                      _Badge(
                          text: tierName,
                          fg: tierColor,
                          bg: tierColor.withOpacity(0.1)),
                      const SizedBox(width: 5),
                      // Badge points
                      _Badge(
                          text: '+${def.rewardPoints} pts',
                          fg: Colors.amber.shade800,
                          bg: Colors.amber.shade50),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    def.description,
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 10),

                  // Barre de progression
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 5,
                      backgroundColor: Colors.grey.shade100,
                      valueColor: AlwaysStoppedAnimation(
                          isUnlocked
                              ? const Color(0xFFF9A825)
                              : typeColor),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$progress / ${def.target}',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                      if (isUnlocked && userAch.unlockDate != null)
                        Text(
                          'Débloqué le ${_formatDate(userAch.unlockDate!)}',
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.amber.shade700,
                              fontWeight: FontWeight.w500),
                        )
                      else
                        Text(
                          '${(percent * 100).toInt()}%',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isUnlocked
                                  ? Colors.amber.shade700
                                  : typeColor),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color fg;
  final Color bg;

  const _Badge({required this.text, required this.fg, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withOpacity(0.25), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
            fontSize: 9, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }
}
