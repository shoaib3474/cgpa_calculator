import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cgpa_calculator/main.dart';
import 'package:cgpa_calculator/services/storage_service.dart';

void main() {
  testWidgets('home screen renders the GradePoint dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();

    await tester.pumpWidget(const CgpaCalculatorApp());

    expect(find.text('GradePoint'), findsOneWidget);
    expect(find.text('Calculate GPA'), findsOneWidget);
    expect(find.text('Your results will appear here'), findsOneWidget);
  });
}
