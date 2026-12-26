import 'package:cargo_app/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('phone must be 8 digits and start with 6-9', () {
    expect(validatePhone('99112233'), isNull);
    expect(validatePhone('60000000'), isNull);
    expect(validatePhone('5911223'), isNotNull); // 7 оронтой
    expect(validatePhone('59112233'), isNotNull); // 5-аар эхэлсэн
    expect(validatePhone('9911223a'), isNotNull); // үсэгтэй
    expect(validatePhone(''), isNotNull);
  });

  test('password must be at least 6 characters', () {
    expect(validatePassword('123456'), isNull);
    expect(validatePassword('12345'), isNotNull);
  });

  test('track code is 8-20 latin letters or digits', () {
    expect(validateTrackCode('ABC12345'), isNull);
    expect(validateTrackCode('abc12345xyz'), isNull);
    expect(validateTrackCode('ABC1234'), isNotNull); // 7 тэмдэгт
    expect(validateTrackCode('A' * 21), isNotNull); // 21 тэмдэгт
    expect(validateTrackCode('ABC-12345'), isNotNull); // зураас
    expect(validateTrackCode('АБВ12345'), isNotNull); // кирилл үсэг
  });

  test('track code is saved in upper case', () {
    expect(normalizeTrackCode(' abc12345 '), 'ABC12345');
  });

  test('weight must be more than 0 and at most 1000', () {
    expect(validateWeight('2.5'), isNull);
    expect(validateWeight('2,5'), isNull);
    expect(validateWeight('1000'), isNull);
    expect(validateWeight('0'), isNotNull);
    expect(validateWeight('1000.1'), isNotNull);
    expect(validateWeight('abc'), isNotNull);
  });
}
