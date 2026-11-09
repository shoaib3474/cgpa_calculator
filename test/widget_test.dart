import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cgpa_calculator/main.dart';
import 'package:cgpa_calculator/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen renders the GradePoint dashboard', (tester) async {
    await StorageService.instance.init();

    await tester.pumpWidget(const CgpaCalculatorApp());

    expect(find.text('GradePoint'), findsOneWidget);
    expect(find.text('Calculate GPA'), findsOneWidget);
    expect(find.text('Make every semester\ncount.'), findsOneWidget);
  });

  testWidgets('calculates and saves a GPA from entered marks', (tester) async {
    await StorageService.instance.init();
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const CgpaCalculatorApp());
    await tester.ensureVisible(find.text('Calculate GPA'));
    await tester.tap(find.text('Calculate GPA'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), 'Biology');
    await tester.enterText(fields.at(2), '80');
    await tester.enterText(fields.at(3), '100');
    await tester.enterText(fields.at(4), '3');
    await tester.ensureVisible(find.text('Add subject'));
    await tester.tap(find.text('Add subject'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Calculate and save GPA'));
    await tester.tap(find.text('Calculate and save GPA'));
    await tester.pumpAndSettle();

    expect(find.text('4.00'), findsNWidgets(2));
    expect(StorageService.instance.loadSemesters(), hasLength(1));
    expect(
      StorageService.instance
          .loadSemesters()
          .single
          .subjects
          .single
          .marksObtained,
      80,
    );
  });

  testWidgets('saves a custom university percentage cutoff', (tester) async {
    await StorageService.instance.init();
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const CgpaCalculatorApp());
    await tester.tap(find.byTooltip('University scale'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '90');
    await tester.tap(find.text('Save university scale'));
    await tester.pumpAndSettle();

    expect(StorageService.instance.loadFullGpaPercentage(), 90);
    expect(find.text('4.0 GPA starts at'), findsOneWidget);
  });
}
