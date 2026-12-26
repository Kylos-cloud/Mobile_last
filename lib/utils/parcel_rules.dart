import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../models/user_role.dart';

// Ачааны дүрмүүд ба эрхийн шалгалт.
// Энд Flutter, SQL байхгүй тул unit тестээр шалгахад амархан.

/// Засах, устгах нь зөвхөн «Бүртгүүлсэн» төлөвт боломжтой.
bool canEditOrDelete(Parcel parcel) => parcel.status == ParcelStatus.registered;

/// Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ.
bool canSetWeight(Parcel parcel) => parcel.status == ParcelStatus.inWarehouse;

/// Төлөв солих дүрэм. Зөв бол null, буруу бол алдааны мессеж.
String? checkStatusChange(
  ParcelStatus from,
  ParcelStatus to,
  double? weightKg,
) {
  if (from == ParcelStatus.delivered) {
    return 'Ачаа аль хэдийн олгогдсон';
  }
  if (to != from.next) {
    return 'Зөвхөн дараагийн шат руу нэг алхмаар шилжүүлнэ';
  }
  if (to == ParcelStatus.inTransit && weightKg == null) {
    return 'Жин бүртгээгүй ачааг тээвэрлэж болохгүй';
  }
  return null;
}

/// Хэрэглэгч энэ ачааг харж болох эсэх. Админ бүгдийг, хэрэглэгч зөвхөн өөрийнхөө.
bool canViewParcel(AppUser user, Parcel parcel) =>
    user.role == UserRole.admin || parcel.userId == user.id;

/// Ачааг засах, устгах эрх. Зөвхөн эзэн нь, зөвхөн «Бүртгүүлсэн» үед.
/// Админ ачаа засахгүй.
bool canUserModify(AppUser user, Parcel parcel) =>
    user.role == UserRole.user &&
    parcel.userId == user.id &&
    canEditOrDelete(parcel);

/// Router-ийн хамгаалалт. Очих замыг (location) шалгаад
/// өөр зам руу явуулах бол тэр замыг, болох бол null буцаана.
String? redirectFor(AppUser? user, String location) {
  final onAuthPage = location == '/login' || location == '/register';

  // Нэвтрээгүй бол зөвхөн нэвтрэх, бүртгүүлэх хуудас.
  if (user == null) {
    return onAuthPage ? null : '/login';
  }

  final home = user.role == UserRole.admin ? '/admin' : '/user';

  // Нэвтэрсэн хүн нэвтрэх хуудас руу очвол нүүр рүүгээ.
  if (onAuthPage || location == '/') {
    return home;
  }
  // Хэрэглэгч админы зам руу, админ хэрэглэгчийн зам руу очиж болохгүй.
  if (location.startsWith('/admin') && user.role != UserRole.admin) {
    return home;
  }
  if (location.startsWith('/user') && user.role != UserRole.user) {
    return home;
  }
  return null;
}
