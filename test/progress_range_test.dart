import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_plan/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('calorie history filters to the selected date range',
      (tester) async {
    tester.view.physicalSize = const Size(504, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateUtils.dateOnly(DateTime.now());
    final todayKey = _dayKey(today);
    final olderKey = _dayKey(today.subtract(const Duration(days: 14)));
    SharedPreferences.setMockInitialValues({
      'nutriplan_daily_meals_v2': jsonEncode({
        todayKey: [_meal('today meal', 230)],
        olderKey: [_meal('older meal', 410)],
      }),
    });

    await tester.pumpWidget(const NutriPlanApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Build My Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Build My Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    expect(find.text('230 kcal'), findsOneWidget);
    expect(find.text('410 kcal'), findsNothing);

    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    expect(find.text('230 kcal'), findsOneWidget);
    expect(find.text('410 kcal'), findsOneWidget);

    await tester.tap(find.text('All time'));
    await tester.pumpAndSettle();
    expect(find.text('410 kcal'), findsOneWidget);
  });
}

Map<String, dynamic> _meal(String name, double calories) => {
      'name': name,
      'calories': calories,
      'protein': 10,
      'carbohydrates': 20,
      'fat': 5,
    };

String _dayKey(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
