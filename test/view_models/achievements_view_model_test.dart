import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/domain/models/achievement_type.dart';
import 'package:birdid/ui/achievement_page/view_models/achievements_view_model.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AchievementsViewModel vm;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    vm = AchievementsViewModel(db);
    // Reproduit le comportement du DatabaseSeeder : l'app suppose toujours que user 0 existe.
    await db.into(db.users).insert(
      UsersCompanion.insert(id: const Value(0), userName: 'DefaultUser'),
      mode: InsertMode.insertOrReplace,
    );
  });

  tearDown(() async {
    await db.close();
  });

  // ── helpers ────────────────────────────────────────────────────────────────

  Future<int> createAchievement({
    required String name,
    int target = 5,
    int rewardPoints = 10,
    AchievementType type = AchievementType.countTotal,
  }) =>
      db.achievementsDao.insertAchievement(
        AchievementsCompanion.insert(
          name: name,
          description: 'Desc',
          type: type,
          target: target,
          rewardPoints: rewardPoints,
        ),
      );

  Future<void> linkAchievement(
    int userId,
    int achId, {
    bool unlocked = false,
    int progress = 0,
    DateTime? unlockDate,
  }) =>
      db.userAchievementsDao.insertUserAchievement(
        UserAchievementsCompanion.insert(
          userId: userId,
          achievementId: achId,
          unlocked: Value(unlocked),
          currentProgress: Value(progress),
        ),
      );

  // ── Tests état initial ─────────────────────────────────────────────────────

  group('AchievementsViewModel – état initial', () {
    test('isLoading est false avant tout chargement', () {
      expect(vm.isLoading, false);
    });

    test('unlockedCount est 0 avant chargement', () {
      expect(vm.unlockedCount, 0);
    });

    test('totalCount est 0 avant chargement', () {
      expect(vm.totalCount, 0);
    });

    test('totalRewardPoints est 0 avant chargement', () {
      expect(vm.totalRewardPoints, 0);
    });

    test('lockedCount est 0 avant chargement', () {
      expect(vm.lockedCount, 0);
    });
  });

  // ── Tests après chargement ─────────────────────────────────────────────────

  group('AchievementsViewModel – après loadAchievements', () {
    test('totalCount retourne le nombre total de succès liés', () async {
      final achId1 = await createAchievement(name: 'A1');
      final achId2 = await createAchievement(name: 'A2');
      final achId3 = await createAchievement(name: 'A3');
      await db.usersDao.insertUser(UsersCompanion.insert(userName: 'U'));
      await linkAchievement(0, achId1);
      await linkAchievement(0, achId2);
      await linkAchievement(0, achId3);

      await vm.loadAchievements();

      expect(vm.totalCount, 3);
    });

    test('unlockedCount retourne uniquement les succès débloqués', () async {
      final achId1 = await createAchievement(name: 'Débloqué');
      final achId2 = await createAchievement(name: 'Verrouillé');
      await linkAchievement(0, achId1, unlocked: true);
      await linkAchievement(0, achId2, unlocked: false);

      await vm.loadAchievements();

      expect(vm.unlockedCount, 1);
      expect(vm.lockedCount, 1);
    });

    test('totalRewardPoints somme uniquement les points des succès débloqués', () async {
      final achId1 = await createAchievement(name: 'A1', rewardPoints: 20);
      final achId2 = await createAchievement(name: 'A2', rewardPoints: 30);
      final achId3 = await createAchievement(name: 'A3', rewardPoints: 50);
      await linkAchievement(0, achId1, unlocked: true);
      await linkAchievement(0, achId2, unlocked: true);
      await linkAchievement(0, achId3, unlocked: false);

      await vm.loadAchievements();

      expect(vm.totalRewardPoints, 50);
    });

    test('unlockedAchievements ne retourne que les succès débloqués', () async {
      final achId1 = await createAchievement(name: 'Débloqué 1');
      final achId2 = await createAchievement(name: 'Verrouillé');
      final achId3 = await createAchievement(name: 'Débloqué 2');
      await linkAchievement(0, achId1, unlocked: true);
      await linkAchievement(0, achId2, unlocked: false);
      await linkAchievement(0, achId3, unlocked: true);

      await vm.loadAchievements();

      expect(vm.unlockedAchievements.length, 2);
      expect(vm.unlockedAchievements.every((a) => a.userAchievement.unlocked), true);
    });

    test('lockedAchievements ne retourne que les succès verrouillés', () async {
      final achId1 = await createAchievement(name: 'Débloqué');
      final achId2 = await createAchievement(name: 'Verrouillé 1');
      final achId3 = await createAchievement(name: 'Verrouillé 2');
      await linkAchievement(0, achId1, unlocked: true);
      await linkAchievement(0, achId2, unlocked: false);
      await linkAchievement(0, achId3, unlocked: false);

      await vm.loadAchievements();

      expect(vm.lockedAchievements.length, 2);
      expect(vm.lockedAchievements.every((a) => !a.userAchievement.unlocked), true);
    });

    test('lockedAchievements est trié par progression décroissante', () async {
      final achId1 = await createAchievement(name: 'Proche', target: 10);
      final achId2 = await createAchievement(name: 'Loin', target: 10);
      await linkAchievement(0, achId1, unlocked: false, progress: 8);
      await linkAchievement(0, achId2, unlocked: false, progress: 2);

      await vm.loadAchievements();

      final locked = vm.lockedAchievements;
      expect(locked.first.achievement.name, 'Proche');
      expect(locked.last.achievement.name, 'Loin');
    });

    test('isLoading est false une fois le chargement terminé', () async {
      await vm.loadAchievements();
      expect(vm.isLoading, false);
    });

    test('La liste est vide si aucun succès n\'est lié à l\'utilisateur', () async {
      await vm.loadAchievements();
      expect(vm.totalCount, 0);
      expect(vm.unlockedAchievements, isEmpty);
      expect(vm.lockedAchievements, isEmpty);
    });
  });
}
