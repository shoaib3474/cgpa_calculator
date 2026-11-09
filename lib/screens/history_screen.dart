import 'package:flutter/material.dart';
import '../models/semester.dart';
import '../services/calculation_service.dart';
import '../services/storage_service.dart';
import '../utils/app_theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late List<SemesterRecord> records;

  @override
  void initState() {
    super.initState();
    records = StorageService.instance.loadSemesters();
  }

  double get cgpa => records.isEmpty
      ? 0
      : CalculationService.weightedCgpa(
          records.map((record) => (gpa: record.gpa, credits: record.credits)),
        );

  double get totalCredits =>
      records.fold<double>(0, (sum, record) => sum + record.credits);

  Future<void> _remove(SemesterRecord record) async {
    final updated = records.where((item) => item.id != record.id).toList();
    await StorageService.instance.saveSemesters(updated);
    if (mounted) setState(() => records = updated);
  }

  String _date(SemesterRecord record) =>
      record.createdAt.toLocal().toString().split(' ').first;

  String _formatMark(double value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : value.toString();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Your progress')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                const Text(
                  'The work you’ve put in,\nat a glance.',
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontSize: 30,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Review your semester results and overall progress.',
                  style: TextStyle(color: AppTheme.muted, fontSize: 14),
                ),
                const SizedBox(height: 20),
                Container(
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
                              'CUMULATIVE GPA',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              records.isEmpty ? '—' : cgpa.toStringAsFixed(2),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 44,
                                height: 1.1,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${records.length} ${records.length == 1 ? 'semester' : 'semesters'} · ${totalCredits.toStringAsFixed(1)} credits',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.insights_rounded,
                        color: AppTheme.lime,
                        size: 44,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Semester records',
                        style: TextStyle(
                          color: AppTheme.ink,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${records.length} total',
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (records.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.auto_graph_rounded,
                            color: AppTheme.green,
                            size: 34,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Your history is waiting',
                            style: TextStyle(
                              color: AppTheme.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Calculate a semester GPA and it will be saved here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.muted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...records.reversed.map(
                    (record) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: const EdgeInsets.fromLTRB(
                                16,
                                6,
                                8,
                                6,
                              ),
                              leading: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE9F2E6),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.event_note_rounded,
                                  color: AppTheme.green,
                                ),
                              ),
                              title: Text(
                                record.name,
                                style: const TextStyle(
                                  color: AppTheme.ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              subtitle: Text(
                                '${record.credits.toStringAsFixed(1)} credits · ${_date(record)}',
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                  fontSize: 12,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    record.gpa.toStringAsFixed(2),
                                    style: const TextStyle(
                                      color: AppTheme.green,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete ${record.name}',
                                    onPressed: () => _remove(record),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppTheme.muted,
                                      size: 21,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (record.subjects.isNotEmpty)
                              ExpansionTile(
                                tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                childrenPadding:
                                    const EdgeInsets.only(bottom: 8),
                                leading: const Icon(
                                  Icons.menu_book_rounded,
                                  color: AppTheme.green,
                                  size: 19,
                                ),
                                title: Text(
                                  '${record.subjects.length} subjects',
                                  style: const TextStyle(
                                    color: AppTheme.ink,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                children: record.subjects.map((subject) {
                                  final marks = subject.marksObtained;
                                  final total = subject.totalMarks;
                                  final description = marks != null &&
                                          total != null
                                      ? '${_formatMark(marks)} / ${_formatMark(total)} marks · ${subject.creditHours.toStringAsFixed(1)} credits'
                                      : 'Grade ${subject.grade ?? '—'} · ${subject.creditHours.toStringAsFixed(1)} credits';
                                  return ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.fromLTRB(
                                      56,
                                      0,
                                      20,
                                      0,
                                    ),
                                    title: Text(
                                      subject.name,
                                      style: const TextStyle(
                                        color: AppTheme.ink,
                                        fontSize: 13,
                                      ),
                                    ),
                                    subtitle: Text(
                                      description,
                                      style: const TextStyle(
                                        color: AppTheme.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}
