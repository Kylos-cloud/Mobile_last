import 'package:sqflite/sqflite.dart';

import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../models/status_history.dart';
import '../utils/app_exception.dart';
import '../utils/parcel_rules.dart';
import '../utils/price.dart';
import '../utils/validators.dart';
import 'app_database.dart';

/// parcels, status_history хүснэгттэй ажиллах бүх SQL энд байна.
class ParcelRepository {
  Future<Database> get _db => AppDatabase.instance.database;

  // Ачааг эзний нэр, утастай нь хамт авах SELECT.
  static const _selectWithOwner = '''
SELECT p.*, u.name AS owner_name, u.phone AS owner_phone
FROM parcels p
JOIN users u ON u.id = p.user_id''';

  /// Хэрэглэгчийн зөвхөн өөрийн ачаа.
  Future<List<Parcel>> getUserParcels(int userId) async {
    final db = await _db;
    final rows = await db.rawQuery(
      '$_selectWithOwner WHERE p.user_id = ? ORDER BY p.id DESC',
      [userId],
    );
    return rows.map(Parcel.fromMap).toList();
  }

  /// Админд: бүх ачаа. Трак код эсвэл эзний утсаар хайж, төлвөөр шүүнэ.
  Future<List<Parcel>> getAllParcels({
    String search = '',
    ParcelStatus? status,
  }) async {
    final conditions = <String>[];
    final args = <Object>[];

    if (search.isNotEmpty) {
      conditions.add('(p.track_code LIKE ? OR u.phone LIKE ?)');
      args.add('%${search.toUpperCase()}%');
      args.add('%$search%');
    }
    if (status != null) {
      conditions.add('p.status = ?');
      args.add(status.name);
    }

    var sql = _selectWithOwner;
    if (conditions.isNotEmpty) {
      sql += ' WHERE ${conditions.join(' AND ')}';
    }
    sql += ' ORDER BY p.id DESC';

    final db = await _db;
    final rows = await db.rawQuery(sql, args);
    return rows.map(Parcel.fromMap).toList();
  }

  /// Төлөв тус бүрд хэдэн ачаа байгаа.
  Future<Map<ParcelStatus, int>> countByStatus() async {
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT status, COUNT(*) AS cnt FROM parcels GROUP BY status',
    );
    // Ачаагүй төлөв ч 0 гэж харагдана.
    final counts = {for (final s in ParcelStatus.values) s: 0};
    for (final row in rows) {
      counts[ParcelStatus.fromName(row['status'] as String)] =
          row['cnt'] as int;
    }
    return counts;
  }

  Future<Parcel?> getParcel(int id) async {
    final db = await _db;
    final rows = await db.rawQuery('$_selectWithOwner WHERE p.id = ?', [id]);
    if (rows.isEmpty) {
      return null;
    }
    return Parcel.fromMap(rows.first);
  }

  Future<List<StatusHistory>> getHistory(int parcelId) async {
    final db = await _db;
    final rows = await db.query(
      'status_history',
      where: 'parcel_id = ?',
      whereArgs: [parcelId],
      orderBy: 'id ASC',
    );
    return rows.map(StatusHistory.fromMap).toList();
  }

  /// Трак код давхардаж байгаа эсэх. Засах үед өөрийгөө тоолохгүй (exceptId).
  Future<bool> trackCodeExists(String trackCode, {int? exceptId}) async {
    final db = await _db;
    final rows = await db.query(
      'parcels',
      columns: ['id'],
      where: 'track_code = ? AND id != ?',
      whereArgs: [trackCode, exceptId ?? -1],
    );
    return rows.isNotEmpty;
  }

  /// Ачаа нэмэх. Ачаа ба анхны түүхийг нэг transaction-д бичнэ:
  /// аль нэг нь бүтэлгүйтвэл хоёулаа хадгалагдахгүй.
  /// Шинэ ачааны id-г буцаана (Firebase руу хуулахад хэрэгтэй).
  Future<int> addParcel(
    int userId,
    String trackCode,
    String description,
  ) async {
    final code = normalizeTrackCode(trackCode);
    if (await trackCodeExists(code)) {
      throw AppException('Энэ трак код бүртгэлтэй байна');
    }
    final now = DateTime.now();
    final parcel = Parcel(
      userId: userId,
      trackCode: code,
      description: description.trim(),
      createdAt: now,
    );

    final db = await _db;
    return db.transaction((txn) async {
      final parcelId = await txn.insert('parcels', parcel.toMap());
      final history = StatusHistory(
        parcelId: parcelId,
        status: ParcelStatus.registered,
        changedAt: now,
      );
      await txn.insert('status_history', history.toMap());
      return parcelId;
    });
  }

  /// Засах. WHERE дотор эзэн ба «Бүртгүүлсэн» төлөвийг шалгадаг тул
  /// өөр хүний эсвэл явсан ачаа өөрчлөгдөхгүй.
  Future<void> updateParcel(
    int parcelId,
    int userId,
    String trackCode,
    String description,
  ) async {
    final code = normalizeTrackCode(trackCode);
    if (await trackCodeExists(code, exceptId: parcelId)) {
      throw AppException('Энэ трак код бүртгэлтэй байна');
    }
    final db = await _db;
    final changed = await db.update(
      'parcels',
      {'track_code': code, 'description': description.trim()},
      where: 'id = ? AND user_id = ? AND status = ?',
      whereArgs: [parcelId, userId, ParcelStatus.registered.name],
    );
    if (changed == 0) {
      throw AppException('Зөвхөн «Бүртгүүлсэн» төлөвтэй ачааг засна');
    }
  }

  Future<void> deleteParcel(int parcelId, int userId) async {
    final db = await _db;
    final deleted = await db.delete(
      'parcels',
      where: 'id = ? AND user_id = ? AND status = ?',
      whereArgs: [parcelId, userId, ParcelStatus.registered.name],
    );
    if (deleted == 0) {
      throw AppException('Зөвхөн «Бүртгүүлсэн» төлөвтэй ачааг устгана');
    }
  }

  /// Жин бүртгэхэд үнийг автоматаар бодож хамт хадгална.
  Future<void> setWeight(int parcelId, double weightKg) async {
    if (weightKg <= 0 || weightKg > 1000) {
      throw AppException('Жин 0-ээс их, 1000 кг хүртэл байна');
    }
    final parcel = await getParcel(parcelId);
    if (parcel == null) {
      throw AppException('Ачаа олдсонгүй');
    }
    if (!canSetWeight(parcel)) {
      throw AppException('Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ');
    }
    final price = calculatePrice(weightKg, tariffPerKg);
    final db = await _db;
    await db.update(
      'parcels',
      {'weight_kg': weightKg, 'price': price},
      where: 'id = ?',
      whereArgs: [parcelId],
    );
  }

  /// Төлөвийг дараагийн шат руу. Төлөв ба түүхийг нэг transaction-д бичнэ.
  Future<void> advanceStatus(int parcelId) async {
    final db = await _db;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'parcels',
        where: 'id = ?',
        whereArgs: [parcelId],
      );
      if (rows.isEmpty) {
        throw AppException('Ачаа олдсонгүй');
      }
      final parcel = Parcel.fromMap(rows.first);
      final next = parcel.status.next;
      if (next == null) {
        throw AppException('Ачаа аль хэдийн олгогдсон');
      }
      final error = checkStatusChange(parcel.status, next, parcel.weightKg);
      if (error != null) {
        throw AppException(error);
      }

      await txn.update(
        'parcels',
        {'status': next.name},
        where: 'id = ?',
        whereArgs: [parcelId],
      );
      final history = StatusHistory(
        parcelId: parcelId,
        status: next,
        changedAt: DateTime.now(),
      );
      await txn.insert('status_history', history.toMap());
    });
  }
}
