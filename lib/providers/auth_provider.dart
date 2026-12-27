import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cloud_sync.dart';
import '../data/user_repository.dart';
import '../models/app_user.dart';
import '../utils/app_exception.dart';

/// Нэвтэрсэн хэрэглэгчийг хадгална.
/// Апп хаагаад нээхэд нэвтэрсэн хэвээр байлгахын тулд
/// хэрэглэгчийн id-г shared_preferences-д хадгална (нууц үг биш!).
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo, this._cloud);

  final UserRepository _repo;
  final CloudSync _cloud;
  static const _userIdKey = 'logged_in_user_id';

  AppUser? _user;
  AppUser? get currentUser => _user;
  bool get isLoggedIn => _user != null;

  /// Апп асах үед өмнө нэвтэрсэн хэрэглэгчийг сэргээнэ.
  Future<void> loadSavedLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_userIdKey);
    if (userId != null) {
      _user = await _repo.findById(userId);
    }
    notifyListeners();
  }

  /// Амжилттай бол null, алдаатай бол мессеж буцаана.
  Future<String?> login(String phone, String password) async {
    try {
      final user = await _repo.login(phone.trim(), password);
      // Security Rules ажиллахын тулд Firebase-д бас нэвтэрнэ.
      await _cloud.signIn(user, password);
      await _saveLogin(user);
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  /// Бүртгүүлээд шууд нэвтэрнэ.
  Future<String?> register(String name, String phone, String password) async {
    try {
      final user = await _repo.register(name.trim(), phone.trim(), password);
      await _cloud.signIn(user, password);
      await _saveLogin(user);
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await _cloud.signOut();
    _user = null;
    notifyListeners();
  }

  Future<void> _saveLogin(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, user.id!);
    _user = user;
    notifyListeners();
  }
}
