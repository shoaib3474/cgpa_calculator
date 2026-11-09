import 'package:flutter_test/flutter_test.dart';
import 'package:cgpa_calculator/models/subject.dart';
import 'package:cgpa_calculator/services/calculation_service.dart';

void main() {
  const scale = {'A': 4.0, 'B+': 3.3, 'B': 3.0, 'F': 0.0};
  test('calculates credit-weighted GPA', () {
    final result = CalculationService.weightedGpa([
      const Subject(name: 'Programming', creditHours: 3, grade: 'A'),
      const Subject(name: 'Math', creditHours: 3, grade: 'B+'),
      const Subject(name: 'English', creditHours: 2, grade: 'B'),
    ], scale);
    expect(result, closeTo(3.4875, 0.0001));
  });
  test('calculates credit-weighted CGPA', () {
    final result = CalculationService.weightedCgpa([
      (gpa: 3.0, credits: 15.0), (gpa: 4.0, credits: 18.0),
    ]);
    expect(result, closeTo(3.5454545, 0.0001));
  });
  test('rejects empty subject list', () {
    expect(() => CalculationService.weightedGpa([], scale), throwsArgumentError);
  });
}
