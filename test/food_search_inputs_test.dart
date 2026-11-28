// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_plan/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('food name and barcode search inputs use nut-white fill',
      (tester) async {
    tester.view.physicalSize = const Size(504, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const NutriPlanApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Build My Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Build My Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();

    final fields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields, hasLength(2));
    for (final field in fields) {
      expect(field.decoration?.filled, isTrue);
      expect(field.decoration?.fillColor, const Color(0xFFD5B58B));
    }
  });
}
