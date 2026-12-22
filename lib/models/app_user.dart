import 'user_role.dart';

class AppUser {
  const AppUser({
    this.id,
    required this.name,
    required this.phone,
    required this.passwordHash,
    required this.role,
  });

  final int? id;
  final String name;
  final String phone;
  final String passwordHash;
  final UserRole role;

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
        id: map['id'] as int?,
        name: map['name'] as String,
        phone: map['phone'] as String,
        passwordHash: map['password_hash'] as String,
        role: UserRole.fromName(map['role'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'phone': phone,
        'password_hash': passwordHash,
        'role': role.name,
      };
}
