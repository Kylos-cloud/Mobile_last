import 'package:cargo_app/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('money is shown with commas and ₮', () {
    expect(formatMoney(3000), '3,000₮');
    expect(formatMoney(6250), '6,250₮');
    expect(formatMoney(1234567), '1,234,567₮');
    expect(formatMoney(500), '500₮');
  });

  test('date is shown as yyyy-mm-dd hh:mm', () {
    expect(formatDate(DateTime(2026, 1, 5, 9, 7)), '2026-01-05 09:07');
  });
}
