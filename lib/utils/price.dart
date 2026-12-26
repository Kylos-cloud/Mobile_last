/// Оюутны кодын сүүлийн цифр. Өөрийн кодоор солиорой!
const studentCodeLastDigit = 0;

/// Хамгийн бага үнэ (₮).
const minPrice = 3000;

/// 1 кг-ийн тариф = 2500 + 100 × (оюутны кодын сүүлийн цифр).
/// Жишээ: 7 бол 2500 + 700 = 3200₮.
int tariffFor(int lastDigit) => 2500 + 100 * lastDigit;

/// Энэ аппын тариф.
final tariffPerKg = tariffFor(studentCodeLastDigit);

/// Үнэ = жин × тариф, бүхэл төгрөгт дугуйлна. 3000₮-өөс бага бол 3000₮.
int calculatePrice(double weightKg, int tariff) {
  final price = (weightKg * tariff).round();
  if (price < minPrice) {
    return minPrice;
  }
  return price;
}
