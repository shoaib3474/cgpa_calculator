import 'package:flutter/material.dart';
import '../models/semester.dart';
import '../services/calculation_service.dart';
import '../services/storage_service.dart';
import '../utils/app_theme.dart';
import 'gpa_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<SemesterRecord> records;
  late double fullGpaAtPercentage;

  @override
  void initState() {
    super.initState();
    records = StorageService.instance.loadSemesters();
    fullGpaAtPercentage = StorageService.instance.loadFullGpaPercentage();
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      records = StorageService.instance.loadSemesters();
      fullGpaAtPercentage = StorageService.instance.loadFullGpaPercentage();
    });
  }

  double get cgpa => records.isEmpty
      ? 0
      : CalculationService.weightedCgpa(
          records.map((record) => (gpa: record.gpa, credits: record.credits)),
        );

  double get totalCredits =>
      records.fold<double>(0, (sum, record) => sum + record.credits);

  Future<void> _open(Widget page) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppTheme.forest,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: AppTheme.lime,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Text('GradePoint'),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'University scale',
              onPressed: () => _open(const SettingsScreen()),
              icon: const Icon(Icons.tune_rounded),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
                children: [
                  const Text(
                    'YOUR ACADEMIC SPACE',
                    style: TextStyle(
                      color: AppTheme.green,
                      fontSize: 11,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Make every semester\ncount.',
                    style: TextStyle(
                      color: AppTheme.ink,
                      fontSize: 34,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your marks, GPA, and progress — all in one place.',
                    style: TextStyle(color: AppTheme.muted, fontSize: 15),
                  ),
                  const SizedBox(height: 22),
                  _GpaHero(
                    cgpa: cgpa,
                    hasRecords: records.isNotEmpty,
                    semesterCount: records.length,
                    fullGpaAtPercentage: fullGpaAtPercentage,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          icon: Icons.menu_book_rounded,
                          label: 'SEMESTERS',
                          value: '${records.length}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MiniStat(
                          icon: Icons.schedule_rounded,
                          label: 'CREDIT HOURS',
                          value: totalCredits.toStringAsFixed(1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'What would you like to do?',
                    style: TextStyle(
                      color: AppTheme.ink,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.calculate_rounded,
                          title: 'Calculate GPA',
                          subtitle: 'Enter marks & credits',
                          onTap: () => _open(const GpaScreen()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.insights_rounded,
                          title: 'View history',
                          subtitle: 'See your progress',
                          onTap: () => _open(const HistoryScreen()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 27),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Recent semesters',
                          style: TextStyle(
                            color: AppTheme.ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (records.isNotEmpty)
                        TextButton(
                          onPressed: () => _open(const HistoryScreen()),
                          child: const Text('See all'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  if (records.isEmpty)
                    _EmptyHistory(onCalculate: () => _open(const GpaScreen()))
                  else
                    ...records.reversed.take(3).map(
                          (record) => Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: _SemesterTile(record: record),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _GpaHero extends StatelessWidget {
  const _GpaHero({
    required this.cgpa,
    required this.hasRecords,
    required this.semesterCount,
    required this.fullGpaAtPercentage,
  });

  final double cgpa;
  final bool hasRecords;
  final int semesterCount;
  final double fullGpaAtPercentage;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.forest, Color(0xFF245A49)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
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
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    hasRecords ? cgpa.toStringAsFixed(2) : '—',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 50,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    hasRecords
                        ? '$semesterCount ${semesterCount == 1 ? 'semester' : 'semesters'} recorded'
                        : 'Your journey starts here',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '4.0 at ${fullGpaAtPercentage.toStringAsFixed(fullGpaAtPercentage % 1 == 0 ? 0 : 1)}%',
                      style: const TextStyle(
                        color: AppTheme.lime,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 78,
              height: 78,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: hasRecords ? (cgpa / 4).clamp(0, 1) : 0,
                    strokeWidth: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    valueColor: const AlwaysStoppedAnimation(AppTheme.lime),
                  ),
                  const Text(
                    '/ 4.0',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppTheme.green),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 9,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F2E6),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: AppTheme.green, size: 21),
                ),
                const SizedBox(height: 15),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      );
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.onCalculate});

  final VoidCallback onCalculate;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F2E6),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.auto_graph_rounded,
                  color: AppTheme.green,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A fresh start',
                      style: TextStyle(
                        color: AppTheme.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Your saved semesters will show up here.',
                      style: TextStyle(color: AppTheme.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Calculate your GPA',
                onPressed: onCalculate,
                icon: const Icon(Icons.arrow_forward_rounded),
                color: AppTheme.green,
              ),
            ],
          ),
        ),
      );
}

class _SemesterTile extends StatelessWidget {
  const _SemesterTile({required this.record});

  final SemesterRecord record;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE9F2E6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.event_note_rounded, color: AppTheme.green),
          ),
          title: Text(
            record.name,
            style: const TextStyle(
              color: AppTheme.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            '${record.credits.toStringAsFixed(1)} credit hours · '
            '${record.createdAt.toLocal().toString().split(' ').first}',
            style: const TextStyle(color: AppTheme.muted, fontSize: 12),
          ),
          trailing: Text(
            record.gpa.toStringAsFixed(2),
            style: const TextStyle(
              color: AppTheme.green,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
      );
}
