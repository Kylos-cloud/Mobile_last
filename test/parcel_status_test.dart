import 'package:cargo_app/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('status moves forward one step at a time', () {
    expect(ParcelStatus.registered.next, ParcelStatus.inWarehouse);
    expect(ParcelStatus.arrivedUb.next, ParcelStatus.delivered);
    expect(ParcelStatus.delivered.next, isNull);
  });
}
