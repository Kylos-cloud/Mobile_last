import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';
import '../utils/app_exception.dart';
import '../utils/password.dart';
import 'app_database.dart';

/// users хүснэгттэй ажиллах бүх SQL энд байна.
/// Бүх query параметртэй (?), текст шууд залгахгүй.
class UserRepository {
  Future<Database> get _db => AppDatabase.instance.database;

  Future<bool> phoneExists(String phone) async {
    final db = await _db;
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'phone = ?',
      whereArgs: [phone],
    );
    return rows.isNotEmpty;
  }

  /// Аппаас бүртгүүлсэн хүн үргэлж "user" ролетой.
  Future<AppUser> register(String name, String phone, String password) async {
    if (await phoneExists(phone)) {
      throw AppException('Энэ утасны дугаар бүртгэлтэй байна');
    }
    final user = AppUser(
      name: name,
      phone: phone,
      passwordHash: hashPassword(password),
      role: UserRole.user,
    );
    final db = await _db;
    final id = await db.insert('users', user.toMap());
    return AppUser(
      id: id,
      name: user.name,
      phone: user.phone,
      passwordHash: user.passwordHash,
      role: user.role,
    );
  }

  /// Утас, нууц үгээр нэвтэрнэ. Буруу бол AppException шидэнэ.
  Future<AppUser> login(String phone, String password) async {
    final db = await _db;
    final rows = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
    );
    if (rows.isEmpty) {
      throw AppException('Энэ утсаар бүртгэл олдсонгүй');
    }
    final user = AppUser.fromMap(rows.first);
    // Бичсэн нууц үгийг hash хийгээд хадгалсан hash-тай харьцуулна.
    if (user.passwordHash != hashPassword(password)) {
      throw AppException('Нууц үг буруу байна');
    }
    return user;
  }

  Future<AppUser?> findById(int id) async {
    final db = await _db;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) {
      return null;
    }
    return AppUser.fromMap(rows.first);
  }
}
