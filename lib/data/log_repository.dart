import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/app_constants.dart';
import '../models/day_log.dart';

/// Offline-first persistence for daily logs. Backed by a single Hive box that
/// stores plain maps keyed by day number.
class LogRepository {
  Box get _box => Hive.box(AppConstants.boxLogs);

  DayLog read(int day) {
    final raw = _box.get(day);
    if (raw == null) return DayLog.empty(day);
    return DayLog.fromMap(Map<String, dynamic>.from(raw as Map));
  }

  Future<void> write(DayLog log) async {
    await _box.put(log.day, log.toMap());
  }

  /// All logs that have any recorded content, ordered by day.
  List<DayLog> all() {
    final keys = _box.keys.cast<int>().toList()..sort();
    return keys.map(read).toList();
  }

  /// Every day for which a weight was recorded, ascending.
  List<MapEntry<int, double>> weightSeries() {
    final result = <MapEntry<int, double>>[];
    for (final log in all()) {
      final w = log.weight;
      if (w != null) result.add(MapEntry(log.day, w));
    }
    return result;
  }

  Future<void> resetAll() async {
    await _box.clear();
  }

  /// Full export as pretty JSON (for the Settings → Export action).
  String exportJson() {
    final logs = all().map((l) => l.toMap()).toList();
    return const JsonEncoder.withIndent('  ').convert({
      'app': AppConstants.appName,
      'exportedAt': DateTime.now().toIso8601String(),
      'logs': logs,
    });
  }
}
