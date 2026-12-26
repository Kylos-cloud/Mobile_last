import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';
import '../utils/password.dart';
import 'db_schema.dart';

/// Туршилтын админы бүртгэл. README-д мөн бичсэн.
const adminPhone = '99999999';
const adminPassword = 'admin123';

/// Өгөгдлийн санг нэг л удаа нээгээд бүх газар ашиглана.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  /// Санг хаана. Тестэд шинэ сан нээхийн өмнө дуудна.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), DbSchema.dbName),
      version: DbSchema.version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  /// Өгөгдлийн сан анх үүсэх үед нэг удаа ажиллана.
  Future<void> _onCreate(Database db, int version) async {
    for (final sql in DbSchema.all) {
      await db.execute(sql);
    }

    // Админ аппаас бүртгүүлэх боломжгүй тул энд бэлдэж өгнө.
    final admin = AppUser(
      name: 'Админ',
      phone: adminPhone,
      passwordHash: hashPassword(adminPassword),
      role: UserRole.admin,
    );
    await db.insert('users', admin.toMap());
  }
}
