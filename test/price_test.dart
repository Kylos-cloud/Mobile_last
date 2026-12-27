import 'package:cargo_app/utils/price.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Даалгаврын жишээнүүд (тариф 2500₮).
  test('2.5 kg costs 6250', () {
    expect(calculatePrice(2.5, 2500), 6250);
  });

  test('1.234 kg is rounded to 3085', () {
    expect(calculatePrice(1.234, 2500), 3085);
  });

  test('0.5 kg gets the minimum price 3000', () {
    expect(calculatePrice(0.5, 2500), 3000);
  });

  test('tariff uses the last digit of student code', () {
    expect(tariffFor(0), 2500);
    expect(tariffFor(7), 3200);
  });

  // Миний тариф: код 23B1NUM1414, сүүлийн цифр 4.
  test('my tariff is 2900 per kg', () {
    expect(tariffPerKg, 2900);
    expect(calculatePrice(2.5, tariffPerKg), 7250);
    expect(calculatePrice(1, tariffPerKg), 3000); // 2900 < 3000 тул доод үнэ
  });
}
