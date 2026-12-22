enum UserRole {
  user,
  admin;

  static UserRole fromName(String name) =>
      UserRole.values.firstWhere((r) => r.name == name);
}
