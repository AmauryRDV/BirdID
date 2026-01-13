import 'package:drift/drift.dart';
import '../../app_database.dart';
import '../tables/user_table.dart';

part 'users_dao.g.dart';


@DriftAccessor(tables: [Users])
class UsersDao extends DatabaseAccessor<AppDatabase> with _$UsersDaoMixin {
  UsersDao(super.db);



  Future<int> insertUser(UsersCompanion user) =>
      into(users).insert(user);



  Future<User?> getUser(int id) =>
      (select(users)..where((t) => t.id.equals(id))).getSingleOrNull();



  Future<List<User>> getAllUsers() => select(users).get();



  Future<bool> updateUser(User user) => update(users).replace(user);



  Future<int> deleteUser(int id) =>
      (delete(users)..where((t) => t.id.equals(id))).go();



  Future<void> addPoints(int userId, int points) async {
    final user = await getUser(userId);
    if (user != null) {
      final updated = user.copyWith(points: user.points + points);
      await updateUser(updated);
    }
  }
}
