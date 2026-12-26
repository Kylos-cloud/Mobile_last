import 'package:cargo_app/utils/password.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('password is not stored as plain text', () {
    final hash = hashPassword('admin123');
    expect(hash, isNot('admin123'));
    expect(hash.length, 64); // SHA-256 нь 64 тэмдэгттэй hex
  });

  test(
    'same password gives same hash, different password gives different hash',
    () {
      expect(hashPassword('secret1'), hashPassword('secret1'));
      expect(hashPassword('secret1'), isNot(hashPassword('secret2')));
    },
  );
}
