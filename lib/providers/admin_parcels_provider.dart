import 'package:flutter/foundation.dart';

import '../data/cloud_sync.dart';
import '../data/parcel_repository.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../models/status_history.dart';
import '../utils/app_exception.dart';

/// Админы бүх ачааны жагсаалт, хайлт, шүүлт, тоо.
class AdminParcelsProvider extends ChangeNotifier {
  AdminParcelsProvider(this._repo, this._cloud);

  final ParcelRepository _repo;
  final CloudSync _cloud; // Firebase руу хуулна

  List<Parcel> _parcels = [];
  Map<ParcelStatus, int> _counts = {};
  String _search = '';
  ParcelStatus? _filter; // null бол бүгд
  bool _isLoading = true;
  String? _error;

  List<Parcel> get parcels => _parcels;
  Map<ParcelStatus, int> get counts => _counts;
  ParcelStatus? get filter => _filter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalCount {
    var total = 0;
    for (final c in _counts.values) {
      total += c;
    }
    return total;
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _parcels = await _repo.getAllParcels(search: _search, status: _filter);
      _counts = await _repo.countByStatus();
    } catch (e) {
      _error = 'Ачаа ачааллахад алдаа гарлаа: $e';
    }
    _isLoading = false;
    notifyListeners();
  }

  void setSearch(String text) {
    _search = text.trim();
    load();
  }

  void setFilter(ParcelStatus? status) {
    _filter = status;
    load();
  }

  Future<String?> setWeight(int parcelId, double weightKg) async {
    try {
      await _repo.setWeight(parcelId, weightKg);
      await _cloud.saveParcel(parcelId, isOwner: false);
      await load();
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  Future<String?> advanceStatus(int parcelId) async {
    try {
      await _repo.advanceStatus(parcelId);
      await _cloud.saveParcel(parcelId, isOwner: false);
      await load();
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  Future<Parcel?> getParcel(int id) => _repo.getParcel(id);

  Future<List<StatusHistory>> getHistory(int parcelId) =>
      _repo.getHistory(parcelId);
}
