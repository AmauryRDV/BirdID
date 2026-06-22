class User {
  final int id;
  final String userName;
  final String? email;
  final String? password;
  final String? note;
  final int points;
  final String? avatar;

  User({
    required this.id,
    required this.userName,
    this.email,
    this.password,
    this.note,
    required this.points,
    this.avatar,
  });
}
