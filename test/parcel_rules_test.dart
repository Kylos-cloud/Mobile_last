import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:cargo_app/models/user_role.dart';
import 'package:cargo_app/utils/parcel_rules.dart';
import 'package:flutter_test/flutter_test.dart';

// Тестэд хэрэглэх туслах функцууд.
Parcel makeParcel({
  int userId = 1,
  ParcelStatus status = ParcelStatus.registered,
}) {
  return Parcel(
    id: 10,
    userId: userId,
    trackCode: 'ABC12345',
    description: 'Гутал',
    status: status,
    createdAt: DateTime(2026, 12, 27),
  );
}

AppUser makeUser({int id = 1, UserRole role = UserRole.user}) {
  return AppUser(
    id: id,
    name: 'Бат',
    phone: '99112233',
    passwordHash: 'x',
    role: role,
  );
}

void main() {
  group('status rules', () {
    test('edit and delete only in "registered" status', () {
      expect(
        canEditOrDelete(makeParcel(status: ParcelStatus.registered)),
        isTrue,
      );
      expect(
        canEditOrDelete(makeParcel(status: ParcelStatus.inWarehouse)),
        isFalse,
      );
      expect(
        canEditOrDelete(makeParcel(status: ParcelStatus.delivered)),
        isFalse,
      );
    });

    test('weight only in "arrived at warehouse" status', () {
      expect(
        canSetWeight(makeParcel(status: ParcelStatus.inWarehouse)),
        isTrue,
      );
      expect(
        canSetWeight(makeParcel(status: ParcelStatus.registered)),
        isFalse,
      );
      expect(canSetWeight(makeParcel(status: ParcelStatus.inTransit)), isFalse);
    });

    test('moving one step forward is allowed', () {
      expect(
        checkStatusChange(
          ParcelStatus.registered,
          ParcelStatus.inWarehouse,
          null,
        ),
        isNull,
      );
      expect(
        checkStatusChange(
          ParcelStatus.inWarehouse,
          ParcelStatus.inTransit,
          2.5,
        ),
        isNull,
      );
    });

    test('skipping a step or going back is an error', () {
      expect(
        checkStatusChange(ParcelStatus.registered, ParcelStatus.inTransit, 2.5),
        isNotNull,
      );
      expect(
        checkStatusChange(
          ParcelStatus.inTransit,
          ParcelStatus.inWarehouse,
          2.5,
        ),
        isNotNull,
      );
    });

    test('parcel without weight cannot go to "in transit"', () {
      expect(
        checkStatusChange(
          ParcelStatus.inWarehouse,
          ParcelStatus.inTransit,
          null,
        ),
        'Жин бүртгээгүй ачааг тээвэрлэж болохгүй',
      );
    });

    test('delivered parcel cannot move any more', () {
      expect(
        checkStatusChange(ParcelStatus.delivered, ParcelStatus.delivered, 2.5),
        isNotNull,
      );
    });
  });

  group('permissions', () {
    test('user sees only own parcel, admin sees all', () {
      final parcel = makeParcel(userId: 1);
      expect(canViewParcel(makeUser(id: 1), parcel), isTrue);
      expect(canViewParcel(makeUser(id: 2), parcel), isFalse);
      expect(
        canViewParcel(makeUser(id: 99, role: UserRole.admin), parcel),
        isTrue,
      );
    });

    test('only the owner can modify, and admin cannot', () {
      final parcel = makeParcel(userId: 1);
      expect(canUserModify(makeUser(id: 1), parcel), isTrue);
      expect(canUserModify(makeUser(id: 2), parcel), isFalse);
      expect(
        canUserModify(makeUser(id: 1, role: UserRole.admin), parcel),
        isFalse,
      );
      // Агуулахад ирсэн бол эзэн нь ч засахгүй.
      final moved = makeParcel(userId: 1, status: ParcelStatus.inWarehouse);
      expect(canUserModify(makeUser(id: 1), moved), isFalse);
    });
  });

  group('router guard', () {
    test('not logged in goes to /login', () {
      expect(redirectFor(null, '/user'), '/login');
      expect(redirectFor(null, '/admin'), '/login');
      expect(redirectFor(null, '/login'), isNull);
      expect(redirectFor(null, '/register'), isNull);
    });

    test('user cannot open admin pages', () {
      final user = makeUser();
      expect(redirectFor(user, '/admin'), '/user');
      expect(redirectFor(user, '/admin/parcel/5'), '/user');
      expect(redirectFor(user, '/user/parcel/5'), isNull);
    });

    test('admin cannot open user pages', () {
      final admin = makeUser(role: UserRole.admin);
      expect(redirectFor(admin, '/user'), '/admin');
      expect(redirectFor(admin, '/user/add'), '/admin');
      expect(redirectFor(admin, '/admin'), isNull);
    });

    test('logged in user on login page goes to own home', () {
      expect(redirectFor(makeUser(), '/login'), '/user');
      expect(redirectFor(makeUser(role: UserRole.admin), '/login'), '/admin');
    });
  });
}
