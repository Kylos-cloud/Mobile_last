import 'package:cargo_app/data/app_database.dart';
import 'package:cargo_app/data/db_schema.dart';
import 'package:cargo_app/data/parcel_repository.dart';
import 'package:cargo_app/data/user_repository.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:cargo_app/models/user_role.dart';
import 'package:cargo_app/utils/app_exception.dart';
import 'package:cargo_app/utils/price.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Repository-г жинхэнэ SQLite дээр шалгана.
// Утсан дээр биш компьютер дээр ажиллуулахын тулд sqflite_common_ffi ашиглав.
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  // Тест бүрийн өмнө хоосон шинэ сан.
  setUp(() async {
    await AppDatabase.instance.close();
    await deleteDatabase(join(await getDatabasesPath(), DbSchema.dbName));
  });

  tearDownAll(() => AppDatabase.instance.close());

  final users = UserRepository();
  final parcels = ParcelRepository();

  test('admin exists when database is created', () async {
    final admin = await users.login(adminPhone, adminPassword);
    expect(admin.role, UserRole.admin);
  });

  test(
    'register: new user gets user role, same phone twice is an error',
    () async {
      final user = await users.register('Бат', '99112233', 'secret1');
      expect(user.role, UserRole.user);
      await expectLater(
        () => users.register('Дорж', '99112233', 'secret2'),
        throwsA(isA<AppException>()),
      );
    },
  );

  test('login with wrong password is an error', () async {
    await users.register('Бат', '99112233', 'secret1');
    await expectLater(
      () => users.login('99112233', 'wrong1'),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          'Нууц үг буруу байна',
        ),
      ),
    );
  });

  test('add parcel saves upper case code and first history row', () async {
    final user = await users.register('Бат', '99112233', 'secret1');
    await parcels.addParcel(user.id!, 'abc12345', 'Гутал');

    final list = await parcels.getUserParcels(user.id!);
    expect(list.length, 1);
    expect(list.first.trackCode, 'ABC12345');
    expect(list.first.status, ParcelStatus.registered);

    final history = await parcels.getHistory(list.first.id!);
    expect(history.length, 1);
    expect(history.first.status, ParcelStatus.registered);
  });

  test('duplicate track code is an error (even in other case)', () async {
    final user = await users.register('Бат', '99112233', 'secret1');
    await parcels.addParcel(user.id!, 'ABC12345', 'Гутал');
    await expectLater(
      () => parcels.addParcel(user.id!, 'abc12345', 'Цүнх'),
      throwsA(isA<AppException>()),
    );
  });

  test('user sees only own parcels', () async {
    final bat = await users.register('Бат', '99112233', 'secret1');
    final dorj = await users.register('Дорж', '88112233', 'secret1');
    await parcels.addParcel(bat.id!, 'BAT00001', 'Гутал');
    await parcels.addParcel(dorj.id!, 'DORJ0001', 'Цүнх');

    final batList = await parcels.getUserParcels(bat.id!);
    expect(batList.map((p) => p.trackCode), ['BAT00001']);
  });

  test('full flow: weight, price, status steps and history', () async {
    final user = await users.register('Бат', '99112233', 'secret1');
    await parcels.addParcel(user.id!, 'ABC12345', 'Гутал');
    final id = (await parcels.getUserParcels(user.id!)).first.id!;

    // Бүртгүүлсэн үед жин оруулж болохгүй.
    await expectLater(
      () => parcels.setWeight(id, 2.5),
      throwsA(isA<AppException>()),
    );

    await parcels.advanceStatus(id); // -> Агуулахад ирсэн
    // Жингүй бол тээвэрлэж болохгүй.
    await expectLater(
      () => parcels.advanceStatus(id),
      throwsA(isA<AppException>()),
    );

    await parcels.setWeight(id, 2.5);
    var parcel = await parcels.getParcel(id);
    expect(
      parcel!.price,
      calculatePrice(2.5, tariffPerKg),
    ); // тариф 2500 үед 6250

    await parcels.advanceStatus(id); // -> Тээвэрлэж байна
    await parcels.advanceStatus(id); // -> УБ-д ирсэн
    await parcels.advanceStatus(id); // -> Олгосон
    parcel = await parcels.getParcel(id);
    expect(parcel!.status, ParcelStatus.delivered);
    await expectLater(
      () => parcels.advanceStatus(id),
      throwsA(isA<AppException>()),
    );

    final history = await parcels.getHistory(id);
    expect(history.map((h) => h.status), ParcelStatus.values);
  });

  test('edit and delete only work in "registered" status', () async {
    final user = await users.register('Бат', '99112233', 'secret1');
    await parcels.addParcel(user.id!, 'ABC12345', 'Гутал');
    final id = (await parcels.getUserParcels(user.id!)).first.id!;

    await parcels.updateParcel(id, user.id!, 'XYZ12345', 'Шинэ тайлбар');
    expect((await parcels.getParcel(id))!.trackCode, 'XYZ12345');

    await parcels.advanceStatus(id);
    await expectLater(
      () => parcels.updateParcel(id, user.id!, 'XYZ12345', 'x'),
      throwsA(isA<AppException>()),
    );
    await expectLater(
      () => parcels.deleteParcel(id, user.id!),
      throwsA(isA<AppException>()),
    );
  });

  test('admin search by track code or phone, filter and counts', () async {
    final bat = await users.register('Бат', '99112233', 'secret1');
    final dorj = await users.register('Дорж', '88445566', 'secret1');
    await parcels.addParcel(bat.id!, 'BAT00001', 'Гутал');
    await parcels.addParcel(dorj.id!, 'DORJ0001', 'Цүнх');
    final dorjParcel = (await parcels.getUserParcels(dorj.id!)).first;
    await parcels.advanceStatus(dorjParcel.id!);

    expect((await parcels.getAllParcels()).length, 2);
    expect((await parcels.getAllParcels(search: 'bat')).first.ownerName, 'Бат');
    expect(
      (await parcels.getAllParcels(search: '8844')).first.trackCode,
      'DORJ0001',
    );
    expect(
      (await parcels.getAllParcels(status: ParcelStatus.inWarehouse)).length,
      1,
    );

    final counts = await parcels.countByStatus();
    expect(counts[ParcelStatus.registered], 1);
    expect(counts[ParcelStatus.inWarehouse], 1);
    expect(counts[ParcelStatus.delivered], 0);
  });
}
