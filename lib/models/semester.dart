import 'subject.dart';

class SemesterRecord {
  final String id;
  final String name;
  final double gpa;
  final double credits;
  final DateTime createdAt;
  final List<Subject> subjects;

  const SemesterRecord({
    required this.id, required this.name, required this.gpa,
    required this.credits, required this.createdAt, this.subjects = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'gpa': gpa, 'credits': credits,
    'createdAt': createdAt.toIso8601String(),
    'subjects': subjects.map((s) => s.toJson()).toList(),
  };

  factory SemesterRecord.fromJson(Map<String, dynamic> json) => SemesterRecord(
    id: json['id'] as String, name: json['name'] as String,
    gpa: (json['gpa'] as num).toDouble(),
    credits: (json['credits'] as num).toDouble(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    subjects: ((json['subjects'] as List?) ?? [])
      .map((e) => Subject.fromJson(Map<String, dynamic>.from(e))).toList(),
  );
}
