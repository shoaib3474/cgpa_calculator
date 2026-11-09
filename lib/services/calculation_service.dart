import '../models/subject.dart';

class CalculationService {
  static const maximumGpa = 4.0;

  static double gpaFromMarks({
    required double marksObtained,
    required double totalMarks,
    required double fullGpaAtPercentage,
  }) {
    if (!marksObtained.isFinite ||
        !totalMarks.isFinite ||
        totalMarks <= 0 ||
        marksObtained < 0 ||
        marksObtained > totalMarks) {
      throw ArgumentError('Marks must be between zero and the total marks.');
    }
    if (!fullGpaAtPercentage.isFinite ||
        fullGpaAtPercentage <= 0 ||
        fullGpaAtPercentage > 100) {
      throw ArgumentError('The 4.0 GPA percentage must be between 1 and 100.');
    }

    final percentage = marksObtained / totalMarks * 100;
    return (percentage / fullGpaAtPercentage * maximumGpa)
        .clamp(0.0, maximumGpa)
        .toDouble();
  }

  static double weightedMarksGpa(
    List<Subject> subjects, {
    required double fullGpaAtPercentage,
  }) {
    if (subjects.isEmpty) throw ArgumentError('Add at least one subject.');
    double weighted = 0, credits = 0;
    for (final subject in subjects) {
      if (subject.name.trim().isEmpty) {
        throw ArgumentError('Subject name is required.');
      }
      if (!subject.creditHours.isFinite ||
          subject.creditHours <= 0 ||
          subject.creditHours > 10) {
        throw ArgumentError(
          'Credit hours must be greater than 0 and no more than 10.',
        );
      }
      final marks = subject.marksObtained;
      final total = subject.totalMarks;
      if (marks == null || total == null) {
        throw ArgumentError('Enter marks and total marks for every subject.');
      }
      weighted += subject.creditHours *
          gpaFromMarks(
            marksObtained: marks,
            totalMarks: total,
            fullGpaAtPercentage: fullGpaAtPercentage,
          );
      credits += subject.creditHours;
    }
    return weighted / credits;
  }

  static double weightedGpa(List<Subject> subjects, Map<String, double> scale) {
    if (subjects.isEmpty) throw ArgumentError('Add at least one subject.');
    double weighted = 0, credits = 0;
    for (final subject in subjects) {
      if (subject.name.trim().isEmpty) {
        throw ArgumentError('Subject name is required.');
      }
      if (subject.creditHours <= 0 || subject.creditHours > 10) {
        throw ArgumentError(
            'Credit hours must be greater than 0 and no more than 10.');
      }
      final grade = subject.grade;
      final points = grade == null ? null : scale[grade];
      if (points == null) {
        throw ArgumentError('Select a valid grade for every subject.');
      }
      weighted += subject.creditHours * points;
      credits += subject.creditHours;
    }
    if (credits == 0) {
      throw ArgumentError('Total credit hours must be greater than zero.');
    }
    return weighted / credits;
  }

  static double weightedCgpa(
      Iterable<({double gpa, double credits})> semesters) {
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
