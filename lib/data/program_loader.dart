import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/daily_plan.dart';

/// Loads the bundled, immutable 90-day plan from assets exactly once.
class ProgramLoader {
  static const String _assetPath = 'assets/data/program_plan.json';
  Program? _cache;

  Future<Program> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString(_assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    _cache = Program.fromJson(json);
    return _cache!;
  }
}
