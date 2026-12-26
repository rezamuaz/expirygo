class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    required this.createdAt,
  });

  final int id;
  final String email;
  final String passwordHash;
  final String passwordSalt;
  final DateTime createdAt;

  factory UserModel.fromRow(Map<String, Object?> row) {
    return UserModel(
      id: row['id'] as int,
      email: row['email'] as String,
      passwordHash: row['password_hash'] as String,
      passwordSalt: row['password_salt'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    );
  }
}
