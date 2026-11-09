import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/semester.dart';

class StorageService {
  StorageService._();
  static final instance = StorageService._();
  late SharedPreferences _prefs;
  static const _historyKey = 'semester_history_v1';
  static const _scaleKey = 'grade_scale_v1';
  static const _fullGpaPercentageKey = 'full_gpa_percentage_v1';
  static const defaultFullGpaPercentage = 80.0;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  List<SemesterRecord> loadSemesters() {
    try {
      final raw = _prefs.getString(_historyKey);
      if (raw == null) return [];
      final decoded = jsonDecode(raw) as List;
      return decoded
          .map((e) => SemesterRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSemesters(List<SemesterRecord> records) async {
    await _prefs.setString(
        _historyKey, jsonEncode(records.map((e) => e.toJson()).toList()));
  }

  Map<String, double> loadScale() {
    const defaults = {
      'A': 4.0,
      'A-': 3.7,
      'B+': 3.3,
      'B': 3.0,
      'B-': 2.7,
      'C+': 2.3,
      'C': 2.0,
      'D': 1.0,
      'F': 0.0
    };
    try {
      final raw = _prefs.getString(_scaleKey);
      if (raw == null) return defaults;
      return Map<String, double>.from((jsonDecode(raw) as Map)
          .map((k, v) => MapEntry(k.toString(), (v as num).toDouble())));
    } catch (_) {
      return defaults;
    }
  }

  Future<void> saveScale(Map<String, double> scale) =>
      _prefs.setString(_scaleKey, jsonEncode(scale));

  double loadFullGpaPercentage() {
    final percentage = _prefs.getDouble(_fullGpaPercentageKey);
    if (percentage == null) return defaultFullGpaPercentage;
    if (!percentage.isFinite || percentage <= 0 || percentage > 100) {
      throw const FormatException(
        'The saved percentage for a 4.0 GPA must be between 1 and 100.',
      );
    }
    return percentage;
  }

  Future<void> saveFullGpaPercentage(double percentage) async {
    if (!percentage.isFinite || percentage <= 0 || percentage > 100) {
      throw ArgumentError('The percentage must be between 1 and 100.');
    }
    await _prefs.setDouble(_fullGpaPercentageKey, percentage);
  }
}
