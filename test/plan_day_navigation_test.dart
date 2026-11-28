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

  testWidgets('plan labels and add action follow the selected date',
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

    expect(find.text('TODAY’S NUTRITION'), findsOneWidget);
    expect(find.text('Add food today'), findsOneWidget);

    final previousDay = find.byTooltip('Previous day');
    await tester.ensureVisible(previousDay);
    await tester.pumpAndSettle();
    await tester.tap(previousDay);
    await tester.pumpAndSettle();
    expect(find.text('DAILY NUTRITION'), findsOneWidget);
    expect(find.text('Add food for this day'), findsOneWidget);

    final nextDay = find.byTooltip('Next day');
    await tester.ensureVisible(nextDay);
    await tester.pumpAndSettle();
    await tester.tap(nextDay);
    await tester.pumpAndSettle();
    expect(find.text('TODAY’S NUTRITION'), findsOneWidget);
    expect(find.text('Add food today'), findsOneWidget);
  });
}
