class Subject {
  final String name;
  final double creditHours;
  final String? grade;
  final double? marksObtained;
  final double? totalMarks;

  const Subject({
    required this.name,
    required this.creditHours,
    this.grade,
    this.marksObtained,
    this.totalMarks,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'creditHours': creditHours,
        if (grade != null) 'grade': grade,
        if (marksObtained != null) 'marksObtained': marksObtained,
        if (totalMarks != null) 'totalMarks': totalMarks,
      };

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
        name: json['name'] as String,
        creditHours: (json['creditHours'] as num).toDouble(),
        grade: json['grade'] as String?,
        marksObtained: (json['marksObtained'] as num?)?.toDouble(),
        totalMarks: (json['totalMarks'] as num?)?.toDouble(),
      );
}
