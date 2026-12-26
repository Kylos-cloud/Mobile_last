// Огноо, мөнгийг дэлгэцэд харуулах туслах функцууд.

/// 6250 -> "6,250₮"
String formatMoney(int amount) {
  final text = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    // Арын талаас 3 орон тутамд таслал тавина.
    if (i > 0 && (text.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(text[i]);
  }
  return '$buffer₮';
}

/// 2026-12-27 09:05
String formatDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)} '
      '${two(date.hour)}:${two(date.minute)}';
}
