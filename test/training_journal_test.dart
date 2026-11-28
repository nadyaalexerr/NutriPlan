import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_plan/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('training entry saves locally, reloads, and can be deleted',
      (tester) async {
    tester.view.physicalSize = const Size(504, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NutriPlanApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Build My Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Build My Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    expect(find.text('No training entries yet.'), findsOneWidget);

    await tester.tap(find.text('Log exercise'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Exercise'), 'Test squat');
    await tester.enterText(find.widgetWithText(TextFormField, 'Sets'), '2');
    await tester.enterText(find.widgetWithText(TextFormField, 'Reps'), '8');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Weight (optional)'), '20');
    await tester.tap(find.text('Save exercise'));
    await tester.pumpAndSettle();

    expect(find.text('Test squat'), findsOneWidget);
    expect(find.textContaining('2 sets × 8 reps · 20 kg'), findsOneWidget);

    final preferences = await SharedPreferences.getInstance();
    final saved = jsonDecode(preferences.getString('nutriplan_workspace_v1')!)
        as Map<String, dynamic>;
    final entries = saved['sets'] as List<dynamic>;
    expect(entries.single['exercise'], 'Test squat');
    expect(entries.single['sets'], 2);
    expect(entries.single['reps'], 8);
    expect(entries.single['weightKg'], 20);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const NutriPlanApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Build My Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Build My Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    expect(find.text('Test squat'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete training entry'));
    await tester.pumpAndSettle();
    expect(find.text('No training entries yet.'), findsOneWidget);
    final afterDelete =
        jsonDecode(preferences.getString('nutriplan_workspace_v1')!)
            as Map<String, dynamic>;
    expect(afterDelete['sets'], isEmpty);
  });
}
