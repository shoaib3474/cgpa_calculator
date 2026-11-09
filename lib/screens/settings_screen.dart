import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../utils/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController percentageCtrl;
  String? error;

  @override
  void initState() {
    super.initState();
    percentageCtrl = TextEditingController(
      text: _format(StorageService.instance.loadFullGpaPercentage()),
    );
  }

  @override
  void dispose() {
    percentageCtrl.dispose();
    super.dispose();
  }

  String _format(double value) => value.toStringAsFixed(value % 1 == 0 ? 0 : 1);

  void _selectPreset(double value) {
    setState(() {
      percentageCtrl.text = _format(value);
      error = null;
    });
  }

  Future<void> _save() async {
    final percentage = double.tryParse(percentageCtrl.text.trim());
    if (percentage == null ||
        !percentage.isFinite ||
        percentage <= 0 ||
        percentage > 100) {
      setState(
          () => error = 'Enter a percentage greater than 0 and up to 100.');
      return;
    }

    await StorageService.instance.saveFullGpaPercentage(percentage);
    if (!mounted) return;
    setState(() {
      percentageCtrl.text = _format(percentage);
      error = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your university scale has been saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = double.tryParse(percentageCtrl.text);
    return Scaffold(
      appBar: AppBar(title: const Text('University scale')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppTheme.forest,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.school_rounded, color: AppTheme.lime, size: 28),
                    SizedBox(height: 17),
                    Text(
                      'Make the scale\nmatch your university.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Choose the percentage that earns a perfect 4.0 GPA.',
                      style: TextStyle(color: Colors.white70, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '4.0 GPA starts at',
                        style: TextStyle(
                          color: AppTheme.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Universities use different grading cutoffs. Set yours below; you can also enter any percentage from 1 to 100.',
                        style: TextStyle(
                          color: AppTheme.muted,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: percentageCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() => error = null),
                        decoration: InputDecoration(
                          labelText: 'Percentage for 4.0 GPA',
                          suffixText: '%',
                          prefixIcon: const Icon(Icons.percent_rounded),
                          errorText: error,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'COMMON CUTOFFS',
                        style: TextStyle(
                          color: AppTheme.muted,
                          fontSize: 11,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 9,
                        runSpacing: 8,
                        children: [80.0, 90.0, 95.0].map((value) {
                          final selected = current == value;
                          return ChoiceChip(
                            label: Text('${_format(value)}%'),
                            selected: selected,
                            onSelected: (_) => _selectPreset(value),
                            selectedColor: const Color(0xFFE9F2E6),
                            labelStyle: TextStyle(
                              color: selected ? AppTheme.forest : AppTheme.ink,
                              fontWeight: FontWeight.w700,
                            ),
                            side: const BorderSide(color: AppTheme.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Save university scale'),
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
                      const Row(
                        children: [
                          Icon(
                            Icons.functions_rounded,
                            color: AppTheme.green,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'How your GPA is calculated',
                            style: TextStyle(
                              color: AppTheme.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Each subject percentage is converted proportionally to a 4.0 scale and capped at 4.0. The semester GPA is then weighted by each subject’s credit hours.',
                        style: TextStyle(
                          color: AppTheme.muted,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.cream,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'Example: at an 80% cutoff, 70% → 3.50 GPA and 80% or higher → 4.00 GPA.',
                          style: TextStyle(
                            color: AppTheme.forest,
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your privacy',
                        style: TextStyle(
                          color: AppTheme.ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'GradePoint works offline. Your scale and semester records stay on this device.',
                        style: TextStyle(
                          color: AppTheme.muted,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
