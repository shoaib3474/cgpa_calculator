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
      (gpa: 3.0, credits: 15.0),
      (gpa: 4.0, credits: 18.0),
    ]);
    expect(result, closeTo(3.5454545, 0.0001));
  });
  test('rejects empty subject list', () {
    expect(
        () => CalculationService.weightedGpa([], scale), throwsArgumentError);
  });

  test('converts percentages using the configured 4.0 cutoff', () {
    expect(
      CalculationService.gpaFromMarks(
        marksObtained: 70,
        totalMarks: 100,
        fullGpaAtPercentage: 80,
      ),
      closeTo(3.5, 0.0001),
    );
    expect(
      CalculationService.gpaFromMarks(
        marksObtained: 90,
        totalMarks: 100,
        fullGpaAtPercentage: 90,
      ),
      4,
    );
    expect(
      CalculationService.gpaFromMarks(
        marksObtained: 95,
        totalMarks: 100,
        fullGpaAtPercentage: 80,
      ),
      4,
    );
  });

  test('calculates credit-weighted GPA from marks', () {
    final result = CalculationService.weightedMarksGpa(
      const [
        Subject(
          name: 'Biology',
          creditHours: 3,
          marksObtained: 80,
          totalMarks: 100,
        ),
        Subject(
          name: 'Chemistry',
          creditHours: 1,
          marksObtained: 70,
          totalMarks: 100,
        ),
      ],
      fullGpaAtPercentage: 80,
    );
    expect(result, closeTo(3.875, 0.0001));
  });

  test('rejects invalid marks and invalid 4.0 thresholds', () {
    expect(
      () => CalculationService.gpaFromMarks(
        marksObtained: 105,
        totalMarks: 100,
        fullGpaAtPercentage: 80,
      ),
      throwsArgumentError,
    );
    expect(
      () => CalculationService.gpaFromMarks(
        marksObtained: 70,
        totalMarks: 100,
        fullGpaAtPercentage: 0,
      ),
      throwsArgumentError,
    );
  });
}
