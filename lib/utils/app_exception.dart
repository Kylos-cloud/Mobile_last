/// Хэрэглэгчид харуулах алдаа. Жишээ нь: "Энэ утас бүртгэлтэй байна".
/// Repository шидээд, provider барьж аваад, дэлгэц SnackBar-аар харуулна.
class AppException implements Exception {
  AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
