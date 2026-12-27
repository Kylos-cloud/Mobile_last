import 'package:cargo_app/data/cloud_sync.dart';
import 'package:cargo_app/data/parcel_repository.dart';
import 'package:cargo_app/data/user_repository.dart';
import 'package:cargo_app/providers/auth_provider.dart';
import 'package:cargo_app/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// Widget тест: нэвтрэх дэлгэц validator-ийн алдааг харуулж байгаа эсэх.
// Форм буруу бол өгөгдлийн сан руу хандахгүй тул DB хэрэггүй.
Widget buildTestApp() {
  return ChangeNotifierProvider(
    create: (_) =>
        AuthProvider(UserRepository(), CloudSync(ParcelRepository())),
    child: const MaterialApp(home: LoginScreen()),
  );
}

void main() {
  testWidgets('login screen shows phone and password fields', (tester) async {
    await tester.pumpWidget(buildTestApp());

    expect(find.text('Утас'), findsOneWidget);
    expect(find.text('Нууц үг'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Нэвтрэх'), findsOneWidget);
  });

  testWidgets('empty form shows validation errors', (tester) async {
    await tester.pumpWidget(buildTestApp());

    await tester.tap(find.widgetWithText(FilledButton, 'Нэвтрэх'));
    await tester.pump();

    expect(find.text('Утасны дугаараа оруулна уу'), findsOneWidget);
    expect(find.text('Нууц үг хамгийн багадаа 6 тэмдэгт'), findsOneWidget);
  });

  testWidgets('wrong phone format shows error', (tester) async {
    await tester.pumpWidget(buildTestApp());

    await tester.enterText(find.byType(TextFormField).first, '12345678');
    await tester.tap(find.widgetWithText(FilledButton, 'Нэвтрэх'));
    await tester.pump();

    expect(find.text('Утас 8 оронтой, 6-9-өөр эхэлнэ'), findsOneWidget);
  });
}
