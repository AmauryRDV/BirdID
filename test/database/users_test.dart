import 'package:birdid/data/services/local/app_database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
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

  group('Users Tests', () {
    test('Insère et récupère un utilisateur', () async {
      final id = await db.usersDao.insertUser(
        UsersCompanion.insert(userName: 'TestUser', points: const Value(0)),
      );

      final user = await db.usersDao.getUser(id);
      expect(user?.userName, 'TestUser');
      expect(user?.points, 0);
    });

    test('Les points sont à 0 par défaut', () async {
      final id = await db.usersDao.insertUser(
        UsersCompanion.insert(userName: 'DefaultPoints'),
      );

      final user = await db.usersDao.getUser(id);
      expect(user?.points, 0);
    });

    test('getUser retourne null pour un ID inexistant', () async {
      final user = await db.usersDao.getUser(999);
      expect(user, isNull);
    });

    test('Met à jour le nom et les points', () async {
      final userId = await db.usersDao.insertUser(
        UsersCompanion.insert(userName: 'InitialUser', points: const Value(10)),
      );

      final initial = await db.usersDao.getUser(userId);
      await db.usersDao.updateUser(
        initial!.copyWith(userName: 'UpdatedUser', points: 50),
      );

      final updated = await db.usersDao.getUser(userId);
      expect(updated?.userName, 'UpdatedUser');
      expect(updated?.points, 50);
    });

    test('addPoints incrémente les points correctement', () async {
      final userId = await db.usersDao.insertUser(
        UsersCompanion.insert(userName: 'PointsUser', points: const Value(20)),
      );

      await db.usersDao.addPoints(userId, 30);

      final user = await db.usersDao.getUser(userId);
      expect(user?.points, 50);
    });

    test('deleteUser supprime l\'utilisateur', () async {
      final userId = await db.usersDao.insertUser(
        UsersCompanion.insert(userName: 'ToDelete'),
      );

      await db.usersDao.deleteUser(userId);

      final user = await db.usersDao.getUser(userId);
      expect(user, isNull);
    });
  });
}
