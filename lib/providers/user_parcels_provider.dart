import 'package:flutter/foundation.dart';

import '../data/cloud_sync.dart';
import '../data/parcel_repository.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../models/status_history.dart';
import '../utils/app_exception.dart';

/// Хэрэглэгчийн өөрийн ачаануудын төлөв.
class UserParcelsProvider extends ChangeNotifier {
  UserParcelsProvider(this._repo, this._cloud);

  final ParcelRepository _repo;
  final CloudSync _cloud; // Firebase руу хуулна

  List<Parcel> _parcels = [];
  bool _isLoading = true;
  String? _error;

  List<Parcel> get parcels => _parcels;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Олгогдоогүй ачаануудын нийт төлбөр (жинлээгүй ачаа 0).
  int get totalUnpaid {
    var total = 0;
    for (final p in _parcels) {
      if (p.status != ParcelStatus.delivered) {
        total += p.price ?? 0;
      }
    }
    return total;
  }

  Future<void> load(int userId) async {
    _isLoading = true;
    _error = null;
    // Өөр хэрэглэгч нэвтэрвэл өмнөхийн ачаа харагдахгүй.
    if (_parcels.isNotEmpty && _parcels.first.userId != userId) {
      _parcels = [];
    }
    notifyListeners();
    try {
      _parcels = await _repo.getUserParcels(userId);
    } catch (e) {
      _error = 'Ачаа ачааллахад алдаа гарлаа: $e';
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Жагсаалтаас id-аар хайна. Олдохгүй бол null.
  Parcel? findById(int id) {
    for (final p in _parcels) {
      if (p.id == id) {
        return p;
      }
    }
    return null;
  }

  // Доорх функцууд амжилттай бол null, алдаатай бол мессеж буцаана.

  Future<String?> addParcel(
    int userId,
    String trackCode,
    String description,
  ) async {
    try {
      final parcelId = await _repo.addParcel(userId, trackCode, description);
      await _cloud.saveParcel(parcelId, isOwner: true);
      await load(userId);
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  Future<String?> updateParcel(
    int parcelId,
    int userId,
    String trackCode,
    String description,
  ) async {
    try {
      await _repo.updateParcel(parcelId, userId, trackCode, description);
      await _cloud.saveParcel(parcelId, isOwner: true);
      await load(userId);
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  Future<String?> deleteParcel(int parcelId, int userId) async {
    try {
      await _repo.deleteParcel(parcelId, userId);
      await _cloud.deleteParcel(parcelId);
      await load(userId);
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  Future<Parcel?> getParcel(int id) => _repo.getParcel(id);

  Future<List<StatusHistory>> getHistory(int parcelId) =>
      _repo.getHistory(parcelId);
}
