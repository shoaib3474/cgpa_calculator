class Subject {
  final String name;
  final double creditHours;
  final String grade;
  const Subject({required this.name, required this.creditHours, required this.grade});

  Map<String, dynamic> toJson() => {
    'name': name, 'creditHours': creditHours, 'grade': grade,
  };

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
    name: json['name'] as String,
    creditHours: (json['creditHours'] as num).toDouble(),
    grade: json['grade'] as String,
  );
}
