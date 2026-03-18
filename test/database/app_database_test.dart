import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/domain/models/achievement_type.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('Insert & get back the user', () async {
    final id = await db.usersDao.insertUser(
      UsersCompanion.insert(
        userName: 'TestUser',
        points: const Value(0),
      ),
    );

    final user = await db.usersDao.getUser(id);

    expect(user?.userName, 'TestUser');
    expect(user?.points, 0);
  });

  test('Insert & get back the bird', () async {
    // L'ID est obligatoire dans Birds car il n'est pas auto-incrémenté
    final id = await db.birdsDao.insertBird(
        const BirdsCompanion(
          id: Value(1),
          birdName: Value('TestBird'),
          latinBirdName: Value('Testus Birdus'),
        ));
    final bird = await db.birdsDao.getBird(1);

    expect(bird?.birdName, 'TestBird');
    expect(bird?.id, 1);
  });

  test('Insert & get back the achievement', () async {
    final id = await db.achievementsDao.insertAchievement(
        AchievementsCompanion.insert(
            name: 'Le collector',
            description: 'Un badge de test',
            type: AchievementType.countTotal, // Utilisation de l'enum
            target: 5,
            rewardPoints: 10));
    final achievement = await db.achievementsDao.getAchievementById(id);

    expect(achievement?.name, 'Le collector');
    expect(achievement?.type, AchievementType.countTotal);
    expect(achievement?.target, 5);
  });

  test('Insert & get back observation', () async {
    final userId = await db.usersDao.insertUser(
        UsersCompanion.insert(
          userName: 'TestUserObs',
          points: const Value(0),
        ));
    
    await db.birdsDao.insertBird(
        const BirdsCompanion(
          id: Value(2),
          birdName: Value('ObsBird'),
          latinBirdName: Value('LatinObs'),
        ));

    final date = DateTime.now();
    final hour = DateTime.now();
    
    final observationId = await db.observationsDao.insertObservation(
      ObservationsCompanion.insert(
          userId: userId,
          birdId: 2,
          date: date,
          birdName: 'ObsBird',
          latinBirdName: 'LatinObs',
          hour: hour,
          coordinate: '48.85, 2.35'
      ),);
    final observation = await db.observationsDao.getObservation(observationId);

    expect(observation?.userId, userId);
    expect(observation?.birdId, 2);
    expect(observation?.birdName, 'ObsBird');
  });

  test('Insert & get back user_achievement', () async {
    // Création des parents pour respecter les clés étrangères
    final userId = await db.usersDao.insertUser(
        UsersCompanion.insert(userName: 'AchievementUser'));
    
    final achId = await db.achievementsDao.insertAchievement(
        AchievementsCompanion.insert(
            name: 'Success',
            description: 'Desc',
            type: AchievementType.countUnique,
            target: 1,
            rewardPoints: 5));

    await db.userAchievementsDao.insertUserAchievement(
        UserAchievementsCompanion.insert(
            userId: userId,
            achievementId: achId,
            unlocked: const Value(true),
            currentProgress: const Value(1), // Nouveau champ ajouté
        ));

    final userAchievement = await db.userAchievementsDao.getUserAchievement(userId, achId);

    expect(userAchievement?.userId, userId);
    expect(userAchievement?.achievementId, achId);
    expect(userAchievement?.unlocked, true);
    expect(userAchievement?.currentProgress, 1);
  });
}
