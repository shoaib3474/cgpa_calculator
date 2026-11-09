import 'package:flutter/material.dart';
import '../models/semester.dart';
import '../models/subject.dart';
import '../services/calculation_service.dart';
import '../services/storage_service.dart';
import '../utils/app_theme.dart';
import 'settings_screen.dart';

class GpaScreen extends StatefulWidget {
  const GpaScreen({super.key});

  @override
  State<GpaScreen> createState() => _GpaScreenState();
}

class _GpaScreenState extends State<GpaScreen> {
  final semesterCtrl = TextEditingController(text: 'Semester 1');
  final nameCtrl = TextEditingController();
  final marksCtrl = TextEditingController();
  final totalCtrl = TextEditingController(text: '100');
  final creditCtrl = TextEditingController(text: '3');
  final subjects = <Subject>[];
  double fullGpaAtPercentage = StorageService.defaultFullGpaPercentage;
  double? result;
  String? error;

  @override
  void initState() {
    super.initState();
    fullGpaAtPercentage = StorageService.instance.loadFullGpaPercentage();
  }

  @override
  void dispose() {
    semesterCtrl.dispose();
    nameCtrl.dispose();
    marksCtrl.dispose();
    totalCtrl.dispose();
    creditCtrl.dispose();
    super.dispose();
  }

  void addSubject() {
    final name = nameCtrl.text.trim();
    final marks = double.tryParse(marksCtrl.text);
    final total = double.tryParse(totalCtrl.text);
    final credits = double.tryParse(creditCtrl.text);
    if (name.isEmpty ||
        marks == null ||
        total == null ||
        credits == null ||
        !marks.isFinite ||
        !total.isFinite ||
        !credits.isFinite ||
        total <= 0 ||
        marks < 0 ||
        marks > total ||
        credits <= 0 ||
        credits > 10) {
      setState(() {
        error =
            'Check the subject name, marks, and credit hours. Marks must be between 0 and the total.';
      });
      return;
    }

    setState(() {
      subjects.add(
        Subject(
          name: name,
          creditHours: credits,
          marksObtained: marks,
          totalMarks: total,
        ),
      );
      error = null;
      result = null;
    });
    nameCtrl.clear();
    marksCtrl.clear();
    totalCtrl.text = '100';
    creditCtrl.text = '3';
  }

  Future<void> calculate() async {
    try {
      final percentage = StorageService.instance.loadFullGpaPercentage();
      final gpa = CalculationService.weightedMarksGpa(
        subjects,
        fullGpaAtPercentage: percentage,
      );
      final credits =
          subjects.fold<double>(0, (sum, item) => sum + item.creditHours);
      final record = SemesterRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: semesterCtrl.text.trim().isEmpty
            ? 'Semester'
            : semesterCtrl.text.trim(),
        gpa: gpa,
        credits: credits,
        createdAt: DateTime.now(),
        subjects: List.of(subjects),
      );
      final all = StorageService.instance.loadSemesters()
        ..removeWhere((item) => item.name == record.name)
        ..add(record);
      await StorageService.instance.saveSemesters(all);
      if (!mounted) return;
      setState(() {
        fullGpaAtPercentage = percentage;
        result = gpa;
        error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${record.name} GPA saved to your history.')),
      );
    } on ArgumentError catch (exception) {
      if (mounted) {
        setState(
            () => error = exception.message?.toString() ?? 'Check your marks.');
      }
    } on FormatException catch (exception) {
      if (mounted) setState(() => error = exception.message);
    }
  }

  Future<void> openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
    if (mounted) {
      setState(() {
        fullGpaAtPercentage = StorageService.instance.loadFullGpaPercentage();
      });
    }
  }

  double pointsFor(Subject subject) => CalculationService.gpaFromMarks(
        marksObtained: subject.marksObtained!,
        totalMarks: subject.totalMarks!,
        fullGpaAtPercentage: fullGpaAtPercentage,
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Semester GPA')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                const Text(
                  'Every mark tells\na part of your story.',
                  style: TextStyle(
                    fontSize: 30,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Add your scores and credits to calculate a weighted GPA.',
                  style: TextStyle(color: AppTheme.muted, fontSize: 15),
                ),
                const SizedBox(height: 22),
                _ScaleNotice(
                  percentage: fullGpaAtPercentage,
                  onChange: openSettings,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeading(
                          number: '01',
                          title: 'Name this semester',
                          subtitle: 'Keep your academic records organized.',
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: semesterCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Semester name',
                            hintText: 'e.g. Fall 2026',
                            prefixIcon: Icon(Icons.calendar_today_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeading(
                          number: '02',
                          title: 'Add your subjects',
                          subtitle:
                              'Enter the marks you earned in each course.',
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Subject name',
                            hintText: 'e.g. Biology',
                            prefixIcon: Icon(Icons.menu_book_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: marksCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Marks earned',
                                  hintText: 'e.g. 84',
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                '/',
                                style: TextStyle(
                                  fontSize: 22,
                                  color: AppTheme.muted,
                                ),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: totalCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Total marks',
                                  hintText: 'e.g. 100',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: creditCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Credit hours',
                            hintText: 'e.g. 3',
                            prefixIcon: Icon(Icons.schedule_rounded),
                          ),
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: addSubject,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add subject'),
                        ),
                        if (error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            error!,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (subjects.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Your subjects',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.ink,
                          ),
                        ),
                      ),
                      Text(
                        '${subjects.length} added',
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...subjects.asMap().entries.map((entry) {
                    final subject = entry.value;
                    final percent =
                        subject.marksObtained! / subject.totalMarks! * 100;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Card(
                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.fromLTRB(16, 5, 8, 5),
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.cream,
                            foregroundColor: AppTheme.green,
                            child: Text('${entry.key + 1}'),
                          ),
                          title: Text(
                            subject.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${_formatMark(subject.marksObtained!)} / '
                            '${_formatMark(subject.totalMarks!)} marks  ·  '
                            '${subject.creditHours.toStringAsFixed(1)} credits  ·  '
                            '${percent.toStringAsFixed(1)}%',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                pointsFor(subject).toStringAsFixed(2),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: AppTheme.green,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remove subject',
                                onPressed: () => setState(() {
                                  subjects.removeAt(entry.key);
                                  result = null;
                                }),
                                icon: const Icon(Icons.close_rounded, size: 20),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: calculate,
                  icon: const Icon(Icons.auto_graph_rounded),
                  label: const Text('Calculate and save GPA'),
                ),
                if (result != null) ...[
                  const SizedBox(height: 16),
                  _ResultCard(
                    result: result!,
                    subjectCount: subjects.length,
                    fullGpaAtPercentage: fullGpaAtPercentage,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}

class _ScaleNotice extends StatelessWidget {
  const _ScaleNotice({required this.percentage, required this.onChange});

  final double percentage;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        decoration: BoxDecoration(
          color: const Color(0xFFE9F2E6),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(Icons.tune_rounded, color: AppTheme.green),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '4.0 GPA at ${percentage.toStringAsFixed(percentage % 1 == 0 ? 0 : 1)}%',
                style: const TextStyle(
                  color: AppTheme.forest,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(onPressed: onChange, child: const Text('Change')),
          ],
        ),
      );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE9F2E6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: AppTheme.green,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.result,
    required this.subjectCount,
    required this.fullGpaAtPercentage,
  });

  final double result;
  final int subjectCount;
  final double fullGpaAtPercentage;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppTheme.forest,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR SEMESTER GPA',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    result.toStringAsFixed(2),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 46,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$subjectCount subjects · out of 4.00',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Based on 4.0 at ${fullGpaAtPercentage.toStringAsFixed(fullGpaAtPercentage % 1 == 0 ? 0 : 1)}%',
                    style: const TextStyle(
                      color: AppTheme.lime,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.check_circle_rounded,
              size: 48,
              color: AppTheme.lime,
            ),
          ],
        ),
      );
}

String _formatMark(double value) =>
    value % 1 == 0 ? value.toStringAsFixed(0) : value.toString();
