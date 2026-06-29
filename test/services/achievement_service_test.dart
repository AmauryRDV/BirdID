import 'package:birdid/data/services/local/achievement_service.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/domain/models/achievement_type.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AchievementService service;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    service = AchievementService(db);
  });

  tearDown(() async {
    await db.close();
  });

  // ── helpers ────────────────────────────────────────────────────────────────

  Future<int> createUser({int points = 0}) => db.usersDao.insertUser(
        UsersCompanion.insert(userName: 'TestUser', points: Value(points)),
      );

  Future<void> insertBird({int id = 1, String rarity = 'Commun'}) =>
      db.birdsDao.insertBird(BirdsCompanion(
        id: Value(id),
        birdName: Value('Oiseau $id'),
        latinBirdName: Value('Avis $id'),
        rarity: Value(rarity),
      ));

  Future<int> insertObs(int userId,
      {int birdId = 1, String coordinate = '48.85,2.35'}) {
    final now = DateTime.now();
    return db.observationsDao.insertObservation(
      ObservationsCompanion.insert(
        userId: userId,
        birdId: birdId,
        birdName: 'Oiseau $birdId',
        latinBirdName: 'Avis $birdId',
        date: now,
        hour: now,
        coordinate: coordinate,
      ),
    );
  }

  Future<int> createAchievement({
    required String name,
    required AchievementType type,
    required int target,
    int rewardPoints = 10,
  }) =>
      db.achievementsDao.insertAchievement(
        AchievementsCompanion.insert(
          name: name,
          description: 'Description de test',
          type: type,
          target: target,
          rewardPoints: rewardPoints,
        ),
      );

  Future<void> linkAchievement(int userId, int achId) =>
      db.userAchievementsDao.insertUserAchievement(
        UserAchievementsCompanion.insert(
          userId: userId,
          achievementId: achId,
        ),
      );

  // ── Tests rarityPoints ─────────────────────────────────────────────────────

  group('AchievementService – calcul des points par rareté', () {
    test('addPointsForObservation : Très rare ajoute 50 points', () async {
      final userId = await createUser();
      await service.addPointsForObservation(userId, 'Très rare');
      expect(await service.getUserPoints(userId), 50);
    });

    test('addPointsForObservation : Rare ajoute 25 points', () async {
      final userId = await createUser();
      await service.addPointsForObservation(userId, 'Rare');
      expect(await service.getUserPoints(userId), 25);
    });

    test('addPointsForObservation : Peu commun ajoute 10 points', () async {
      final userId = await createUser();
      await service.addPointsForObservation(userId, 'Peu commun');
      expect(await service.getUserPoints(userId), 10);
    });

    test('addPointsForObservation : rareté quelconque (Commun) ajoute 5 points', () async {
      final userId = await createUser();
      await service.addPointsForObservation(userId, 'Commun');
      expect(await service.getUserPoints(userId), 5);
    });

    test('addPointsForObservation : rareté null ajoute 5 points', () async {
      final userId = await createUser();
      await service.addPointsForObservation(userId, null);
      expect(await service.getUserPoints(userId), 5);
    });

    test('Les points s\'accumulent sur plusieurs observations', () async {
      final userId = await createUser();
      await service.addPointsForObservation(userId, 'Rare');
      await service.addPointsForObservation(userId, 'Commun');
      expect(await service.getUserPoints(userId), 30);
    });
  });

  // ── Tests getUserPoints ────────────────────────────────────────────────────

  group('AchievementService – getUserPoints', () {
    test('Retourne 0 pour un utilisateur sans points', () async {
      final userId = await createUser(points: 0);
      expect(await service.getUserPoints(userId), 0);
    });

    test('Retourne les points initiaux de l\'utilisateur', () async {
      final userId = await createUser(points: 42);
      expect(await service.getUserPoints(userId), 42);
    });

    test('Retourne 0 pour un userId inexistant', () async {
      expect(await service.getUserPoints(9999), 0);
    });
  });

  // ── Tests updateAchievements – countTotal ──────────────────────────────────

  group('AchievementService – updateAchievements (countTotal)', () {
    test('Débloque le succès quand le nombre d\'observations atteint la cible', () async {
      final userId = await createUser();
      await insertBird();
      final achId = await createAchievement(
        name: 'Première obs',
        type: AchievementType.countTotal,
        target: 1,
        rewardPoints: 20,
      );
      await linkAchievement(userId, achId);

      await insertObs(userId);
      await service.updateAchievements(userId);

      final ua = await db.userAchievementsDao.getUserAchievement(userId, achId);
      expect(ua?.unlocked, true);
      expect(ua?.currentProgress, 1);
    });

    test('Ajoute les points de récompense lors du déblocage', () async {
      final userId = await createUser();
      await insertBird();
      final achId = await createAchievement(
        name: 'Observateur',
        type: AchievementType.countTotal,
        target: 1,
        rewardPoints: 30,
      );
      await linkAchievement(userId, achId);

      await insertObs(userId);
      await service.updateAchievements(userId);

      expect(await service.getUserPoints(userId), 30);
    });

    test('Ne débloque pas le succès si la cible n\'est pas atteinte', () async {
      final userId = await createUser();
      await insertBird();
      final achId = await createAchievement(
        name: 'Expert',
        type: AchievementType.countTotal,
        target: 5,
      );
      await linkAchievement(userId, achId);

      await insertObs(userId);
      await service.updateAchievements(userId);

      final ua = await db.userAchievementsDao.getUserAchievement(userId, achId);
      expect(ua?.unlocked, false);
      expect(ua?.currentProgress, 1);
    });

    test('Ne traite pas deux fois un succès déjà débloqué', () async {
      final userId = await createUser();
      await insertBird();
      final achId = await createAchievement(
        name: 'Débloqué',
        type: AchievementType.countTotal,
        target: 1,
        rewardPoints: 10,
      );
      await linkAchievement(userId, achId);

      await insertObs(userId);
      await service.updateAchievements(userId); // 1er appel → déblocage + 10 pts
      await service.updateAchievements(userId); // 2ème appel → ne doit pas re-créditer

      expect(await service.getUserPoints(userId), 10);
    });
  });

  // ── Tests updateAchievements – countUnique ─────────────────────────────────

  group('AchievementService – updateAchievements (countUnique)', () {
    test('Débloque quand le nombre d\'espèces uniques atteint la cible', () async {
      final userId = await createUser();
      await insertBird(id: 1);
      await insertBird(id: 2);
      final achId = await createAchievement(
        name: 'Collectionneur',
        type: AchievementType.countUnique,
        target: 2,
      );
      await linkAchievement(userId, achId);

      await insertObs(userId, birdId: 1);
      await insertObs(userId, birdId: 2);
      await service.updateAchievements(userId);

      final ua = await db.userAchievementsDao.getUserAchievement(userId, achId);
      expect(ua?.unlocked, true);
    });
  });
}
