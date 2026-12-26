// Формын талбаруудыг шалгах функцууд.
// Зөв бол null, буруу бол алдааны мессеж буцаана.
// TextFormField-ийн validator-т шууд өгч болно.

String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Нэрээ оруулна уу';
  }
  return null;
}

/// Утас 8 оронтой, 6, 7, 8, 9-ийн аль нэгээр эхэлнэ.
String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) {
    return 'Утасны дугаараа оруулна уу';
  }
  if (!RegExp(r'^[6-9][0-9]{7}$').hasMatch(phone)) {
    return 'Утас 8 оронтой, 6-9-өөр эхэлнэ';
  }
  return null;
}

/// Нууц үг хамгийн багадаа 6 тэмдэгт.
String? validatePassword(String? value) {
  if (value == null || value.length < 6) {
    return 'Нууц үг хамгийн багадаа 6 тэмдэгт';
  }
  return null;
}

/// Трак код 8-20 тэмдэгт, зөвхөн латин үсэг, тоо.
String? validateTrackCode(String? value) {
  final code = value?.trim() ?? '';
  if (code.isEmpty) {
    return 'Трак кодоо оруулна уу';
  }
  if (!RegExp(r'^[A-Za-z0-9]{8,20}$').hasMatch(code)) {
    return 'Трак код 8-20 тэмдэгт, зөвхөн латин үсэг, тоо';
  }
  return null;
}

/// Трак кодыг том үсгээр хадгална: "abc12345" -> "ABC12345".
String normalizeTrackCode(String value) => value.trim().toUpperCase();

String? validateDescription(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Барааны тайлбар оруулна уу';
  }
  return null;
}

/// Жин 0-ээс их, 1000 кг хүртэл. "2,5" гэж бичсэн ч болно.
String? validateWeight(String? value) {
  final weight = parseWeight(value);
  if (weight == null) {
    return 'Жинг тоогоор оруулна уу';
  }
  if (weight <= 0 || weight > 1000) {
    return 'Жин 0-ээс их, 1000 кг хүртэл байна';
  }
  return null;
}

/// Бичсэн текстийг тоо болгоно, болохгүй бол null.
double? parseWeight(String? value) {
  final text = (value ?? '').trim().replaceAll(',', '.');
  return double.tryParse(text);
}
