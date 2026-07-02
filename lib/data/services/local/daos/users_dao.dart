import 'dart:math';
import 'package:drift/drift.dart';
import '../app_database.dart';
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

  Future<void> updateAvatar(int userId, String avatar) async {
    final user = await getUser(userId);
    if (user != null) {
      await updateUser(user.copyWith(avatar: Value(avatar)));
    }
  }

  Future<void> updateFromRemote(int localId, {
    int? points,
    String? note,
    String? avatar,
  }) async {
    final user = await getUser(localId);
    if (user == null) return;
    // Prend le max des points pour ne pas écraser des points locaux non encore poussés
    final mergedPoints = points != null ? max(user.points, points) : user.points;
    await updateUser(user.copyWith(
      points: mergedPoints,
      note: note != null ? Value(note) : const Value.absent(),
      avatar: (avatar != null && avatar != '0') ? Value(avatar) : const Value.absent(),
    ));
  }
}
