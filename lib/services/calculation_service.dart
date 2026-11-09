import '../models/subject.dart';

class CalculationService {
  static double weightedGpa(List<Subject> subjects, Map<String, double> scale) {
    if (subjects.isEmpty) throw ArgumentError('Add at least one subject.');
    double weighted = 0, credits = 0;
    for (final subject in subjects) {
      if (subject.name.trim().isEmpty) throw ArgumentError('Subject name is required.');
      if (subject.creditHours <= 0 || subject.creditHours > 10) {
        throw ArgumentError('Credit hours must be greater than 0 and no more than 10.');
      }
      final points = scale[subject.grade];
      if (points == null) throw ArgumentError('Select a valid grade for every subject.');
      weighted += subject.creditHours * points;
      credits += subject.creditHours;
    }
    if (credits == 0) throw ArgumentError('Total credit hours must be greater than zero.');
    return weighted / credits;
  }

  static double weightedCgpa(Iterable<({double gpa, double credits})> semesters) {
    double weighted = 0, credits = 0;
    for (final semester in semesters) {
      if (semester.credits <= 0 || semester.gpa < 0 || semester.gpa > 4) {
        throw ArgumentError('Semester GPA or credit hours are invalid.');
      }
      weighted += semester.gpa * semester.credits;
      credits += semester.credits;
    }
    if (credits == 0) throw ArgumentError('Add at least one semester.');
    return weighted / credits;
  }
}
