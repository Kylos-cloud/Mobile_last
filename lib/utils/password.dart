import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Нууц үгийг SHA-256 hash болгоно.
/// Өгөгдлийн санд зөвхөн энэ hash хадгалагдана, ил текст биш.
String hashPassword(String password) {
  final bytes = utf8.encode(password);
  return sha256.convert(bytes).toString();
}
