import 'package:birdid/data/services/local/app_database.dart';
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

  group('Users Tests', () {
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

    test('Update user data', () async {
      // Insert a user first
      final userId = await db.usersDao.insertUser(
        UsersCompanion.insert(
          userName: 'InitialUser',
          points: const Value(10),
        ),
      );

      // Fetch the user to get the latest version
      final initialUser = await db.usersDao.getUser(userId);
      expect(initialUser?.userName, 'InitialUser');
      expect(initialUser?.points, 10);

      // Update the user
      final updatedUser = initialUser!.copyWith(userName: 'UpdatedUser', points:  20);
      await db.usersDao.updateUser(updatedUser);

      // Fetch the user again to verify the update
      final fetchedUser = await db.usersDao.getUser(userId);
      expect(fetchedUser?.userName, 'UpdatedUser');
      expect(fetchedUser?.points, 20);
    });
  });
}
