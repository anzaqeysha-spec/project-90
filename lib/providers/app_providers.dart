import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../data/coach_service.dart';
import '../models/daily_plan.dart';
import '../models/day_log.dart';
import '../models/enums.dart';
import 'log_store.dart';
import 'repository_providers.dart';

/// Bumped whenever a non-theme setting is written (override day, reminders,
/// notification toggle) so dependent providers recompute. Hive itself isn't a
/// listenable here, so this is the single reactive signal for settings.
final settingsVersionProvider = StateProvider<int>((ref) => 0);

/// Which program day is "today" — derived from the start date, clamped to the
/// program length. A settings override lets the user (or a demo) pin a day.
final currentDayProvider = Provider<int>((ref) {
  ref.watch(settingsVersionProvider);
  final program = ref.watch(programProvider);
  final settings = ref.watch(settingsRepositoryProvider);
  final override = settings.overrideDay;
  if (override != null) return override.clamp(1, program.durationDays).toInt();

  final start = DateTime(program.startDate.year, program.startDate.month,
      program.startDate.day);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(start).inDays + 1;
  return diff.clamp(1, program.durationDays).toInt();
});

final todayPlanProvider = Provider<DailyPlan>((ref) {
  final program = ref.watch(programProvider);
  return program.planForDay(ref.watch(currentDayProvider));
});

final dayLogProvider = Provider.family<DayLog, int>((ref, day) {
  ref.watch(logStoreProvider);
  return ref.watch(logStoreProvider.notifier).day(day);
});

final todayLogProvider = Provider<DayLog>((ref) {
  final day = ref.watch(currentDayProvider);
  return ref.watch(dayLogProvider(day));
});

/// Water target expressed in 250 ml glasses.
final waterTargetGlassesProvider = Provider<int>((ref) {
  final liters = ref.watch(programProvider).waterTargetLiters;
  return (liters * 1000 / 250).round();
});

// ---------------------------------------------------------------------------
// Stats — kept intentionally small; the app avoids analytics overload.
// ---------------------------------------------------------------------------

class ProgramStats {
  final int streak; // consecutive fully-won days ending today/yesterday
  final int keptPromises; // total tasks completed across the program
  final int daysCompleted; // days with at least one task done
  final double? currentWeight;
  final double startWeight;
  final double goalWeight;
  final double weightLost; // start - current (>=0 means progress)
  final int daysRemaining;
  final double consistency; // 0..1 across elapsed days

  const ProgramStats({
    required this.streak,
    required this.keptPromises,
    required this.daysCompleted,
    required this.currentWeight,
    required this.startWeight,
    required this.goalWeight,
    required this.weightLost,
    required this.daysRemaining,
    required this.consistency,
  });
}

final programStatsProvider = Provider<ProgramStats>((ref) {
  final program = ref.watch(programProvider);
  final logs = ref.watch(logStoreProvider);
  final currentDay = ref.watch(currentDayProvider);

  int keptPromises = 0;
  int daysCompleted = 0;
  for (final log in logs.values) {
    keptPromises += log.completedTaskCount;
    if (log.completedTaskCount > 0) daysCompleted++;
  }

  // Streak: walk backwards from today while each day is fully won.
  int streak = 0;
  for (int d = currentDay; d >= 1; d--) {
    final log = logs[d];
    if (log != null && log.allTasksDone) {
      streak++;
    } else if (d == currentDay) {
      // today may still be in progress — don't break the streak yet
      continue;
    } else {
      break;
    }
  }

  // Latest recorded weight.
  double? currentWeight;
  for (int d = currentDay; d >= 1; d--) {
    final w = logs[d]?.weight;
    if (w != null) {
      currentWeight = w;
      break;
    }
  }

  final lost = currentWeight == null ? 0.0 : program.startWeight - currentWeight;
  final totalTasks = currentDay * TaskType.values.length;
  final consistency = totalTasks == 0 ? 0.0 : (keptPromises / totalTasks).clamp(0.0, 1.0);

  return ProgramStats(
    streak: streak,
    keptPromises: keptPromises,
    daysCompleted: daysCompleted,
    currentWeight: currentWeight,
    startWeight: program.startWeight,
    goalWeight: program.goalWeight,
    weightLost: lost,
    daysRemaining:
        (program.durationDays - currentDay).clamp(0, program.durationDays).toInt(),
    consistency: consistency.toDouble(),
  );
});

/// Weight change vs the previous recorded weigh-in (kg; +up / -down).
final weightDeltaTodayProvider = Provider<double?>((ref) {
  final logs = ref.watch(logStoreProvider);
  final currentDay = ref.watch(currentDayProvider);
  final todayW = logs[currentDay]?.weight;
  if (todayW == null) return null;
  for (int d = currentDay - 1; d >= 1; d--) {
    final w = logs[d]?.weight;
    if (w != null) return todayW - w;
  }
  return null;
});

/// Assembled context for the coach.
final coachContextProvider = Provider<CoachContext>((ref) {
  final stats = ref.watch(programStatsProvider);
  return CoachContext(
    plan: ref.watch(todayPlanProvider),
    today: ref.watch(todayLogProvider),
    streak: stats.streak,
    daysRemaining: stats.daysRemaining,
    weightDeltaToday: ref.watch(weightDeltaTodayProvider),
    weightLostTotal: stats.weightLost,
    keptPromises: stats.keptPromises,
  );
});

// ---------------------------------------------------------------------------
// Theme
// ---------------------------------------------------------------------------

class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController(this._ref) : super(_ref.read(settingsRepositoryProvider).themeMode);
  final Ref _ref;

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await _ref.read(settingsRepositoryProvider).setThemeMode(mode);
  }
}

final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemeMode>((ref) => ThemeController(ref));

/// Debug/demo helper reused by Settings to jump around the program.
final overrideDayProvider = Provider<int?>((ref) {
  ref.watch(settingsVersionProvider);
  return ref.watch(settingsRepositoryProvider).overrideDay;
});

// Convenience for reading reminder times, recomputed when settings change.
final remindersProvider = Provider<Map<String, int>>((ref) {
  ref.watch(settingsVersionProvider);
  final s = ref.watch(settingsRepositoryProvider);
  return {
    AppConstants.kMorningReminder:
        s.reminderMinutes(AppConstants.kMorningReminder, AppConstants.defaultMorningReminder),
    AppConstants.kWorkoutReminder:
        s.reminderMinutes(AppConstants.kWorkoutReminder, AppConstants.defaultWorkoutReminder),
    AppConstants.kNightReminder:
        s.reminderMinutes(AppConstants.kNightReminder, AppConstants.defaultNightReminder),
  };
});
