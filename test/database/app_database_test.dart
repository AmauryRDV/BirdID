import 'package:birdid/data/datasources/app_database.dart';
import 'package:birdid/data/datasources/local/tables/achievement_table.dart';
import 'package:birdid/data/datasources/local/tables/bird_table.dart';
import 'package:birdid/data/datasources/local/tables/user_table.dart';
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
    final id = await db.birdsDao.insertBird(
        BirdsCompanion.insert(
          birdName: 'TestBird', latinBirdName: '',
        ));
    final bird = await db.birdsDao.getBird(id);

    expect(bird?.birdName, 'TestBird');
    expect(bird?.latinBirdName, '');
  });

  test('Insert & get back the achievement', () async {
    final id = await db.achievementsDao.insertAchievement(
        AchievementsCompanion.insert(
            name: 'Le collector',
            description: 'Un badge de test',
            type: 'Photo',
            target: 5,
            rewardPoints: 10));
    final achievement = await db.achievementsDao.getAchievementById(id);

    expect(achievement?.name, 'Le collector');
    expect(achievement?.description, 'Un badge de test');
    expect(achievement?.type, 'Photo');
    expect(achievement?.target, 5);
    expect(achievement?.rewardPoints, 10);
  });

  test('Insert & get back observation', () async {
    final userId = await db.usersDao.insertUser(
        UsersCompanion.insert(
          userName: 'TestUser',
          points: const Value(0),
        ));
    final birdId = await db.birdsDao.insertBird(
        BirdsCompanion.insert(
          birdName: 'TestBird',
          latinBirdName: '',
        ));
    final bird = await db.birdsDao.getBird(birdId);
    final date = DateTime.now();
    final hour = DateTime.now();
    final birdName = bird?.birdName;
    final latinBirdName = bird?.latinBirdName;
    final coordinate = 'TestCoordinate';
    final observationId = await db.observationsDao.insertObservation(
      ObservationsCompanion.insert(
          userId: userId,
          birdId: birdId,
          date: date,
          birdName: birdName ?? '',
          latinBirdName: latinBirdName ?? '',
          hour: hour,
          coordinate: coordinate
      ),);
    final observation = await db.observationsDao.getObservation(observationId);

    expect(observation?.userId, userId);
    expect(observation?.birdId, birdId);
    expect(observation?.birdName, birdName);
  });

  test('Insert & get back user_achievement', () async {
    final user_achievementId = await db.userAchievementsDao.insertUserAchievement(
        UserAchievementsCompanion.insert(
            userId: (1),
            achievementId: (10),
            unlocked: Value(true),
        ));

    final achievement = await db.userAchievementsDao.getUserAchievement(1, 10);

    expect(achievement?.userId, 1);
    expect(achievement?.achievementId, 10);
    expect(achievement?.unlocked, true);
  });
}

