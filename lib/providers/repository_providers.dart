import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/coach_service.dart';
import '../data/log_repository.dart';
import '../data/program_loader.dart';
import '../data/settings_repository.dart';
import '../models/daily_plan.dart';

/// Injected in main() after the plan asset is loaded, so the UI can read the
/// program synchronously everywhere.
final programProvider = Provider<Program>(
  (ref) => throw UnimplementedError('programProvider must be overridden in main()'),
);

final logRepositoryProvider = Provider<LogRepository>((ref) => LogRepository());

final settingsRepositoryProvider =
    Provider<SettingsRepository>((ref) => SettingsRepository());

final coachServiceProvider = Provider<CoachService>((ref) => const CoachService());
