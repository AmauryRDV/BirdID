import 'models/achievement.dart';
import 'models/achievement_type.dart';

final List<Achievement> initialAchievements = [

  // ── Observations totales ─────────────────────────────────────────────────
  Achievement(
    id: 1,
    name: 'Premiers pas',
    description: 'Enregistrez votre première observation',
    type: AchievementType.countTotal,
    target: 1,
    rewardPoints: 10,
  ),
  Achievement(
    id: 9,
    name: 'Carnet bien rempli',
    description: 'Enregistrez 10 observations',
    type: AchievementType.countTotal,
    target: 10,
    rewardPoints: 30,
  ),
  Achievement(
    id: 2,
    name: 'Observateur assidu',
    description: 'Enregistrez 50 observations',
    type: AchievementType.countTotal,
    target: 50,
    rewardPoints: 100,
  ),
  Achievement(
    id: 10,
    name: 'Expert du terrain',
    description: 'Enregistrez 100 observations',
    type: AchievementType.countTotal,
    target: 100,
    rewardPoints: 250,
  ),

  // ── Espèces uniques ──────────────────────────────────────────────────────
  Achievement(
    id: 3,
    name: 'Collectionneur débutant',
    description: 'Observez 5 espèces différentes',
    type: AchievementType.countUnique,
    target: 5,
    rewardPoints: 50,
  ),
  Achievement(
    id: 11,
    name: 'Naturaliste en herbe',
    description: 'Observez 10 espèces différentes',
    type: AchievementType.countUnique,
    target: 10,
    rewardPoints: 80,
  ),
  Achievement(
    id: 4,
    name: 'Ornithologue amateur',
    description: 'Observez 20 espèces différentes',
    type: AchievementType.countUnique,
    target: 20,
    rewardPoints: 200,
  ),
  Achievement(
    id: 12,
    name: 'Encyclopédie vivante',
    description: 'Observez 50 espèces différentes',
    type: AchievementType.countUnique,
    target: 50,
    rewardPoints: 500,
  ),

  // ── Raretés ──────────────────────────────────────────────────────────────
  Achievement(
    id: 5,
    name: 'Coup de chance',
    description: 'Observez votre premier oiseau rare ou très rare',
    type: AchievementType.raritySpecific,
    target: 1,
    rewardPoints: 150,
  ),
  Achievement(
    id: 6,
    name: 'Chasseur de raretés',
    description: 'Observez 5 oiseaux rares ou très rares',
    type: AchievementType.raritySpecific,
    target: 5,
    rewardPoints: 300,
  ),
  Achievement(
    id: 13,
    name: 'Maître des raretés',
    description: 'Observez 10 oiseaux rares ou très rares',
    type: AchievementType.raritySpecific,
    target: 10,
    rewardPoints: 750,
  ),

  // ── Lieux ────────────────────────────────────────────────────────────────
  Achievement(
    id: 7,
    name: 'Voyageur',
    description: 'Observez des oiseaux dans 3 lieux différents',
    type: AchievementType.locationBased,
    target: 3,
    rewardPoints: 75,
  ),
  Achievement(
    id: 8,
    name: 'Explorateur de contrées',
    description: 'Observez des oiseaux dans 10 lieux différents',
    type: AchievementType.locationBased,
    target: 10,
    rewardPoints: 300,
  ),
  Achievement(
    id: 14,
    name: 'Globe-trotteur',
    description: 'Observez des oiseaux dans 25 lieux différents',
    type: AchievementType.locationBased,
    target: 25,
    rewardPoints: 600,
  ),
];
