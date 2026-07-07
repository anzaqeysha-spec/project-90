import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/log_repository.dart';
import '../models/day_log.dart';
import '../models/enums.dart';
import '../models/reflection.dart';
import '../models/run_log.dart';
import 'repository_providers.dart';

/// Single source of truth for all daily logs. Holds an in-memory map that the
/// whole app watches; every mutation persists to Hive and emits a new map so
/// derived providers (streak, weight series, progress) recompute.
class LogStore extends StateNotifier<Map<int, DayLog>> {
  LogStore(this._repo) : super({}) {
    _load();
  }

  final LogRepository _repo;

  void _load() {
    state = {for (final log in _repo.all()) log.day: log};
  }

  DayLog day(int day) => state[day] ?? DayLog.empty(day);

  Future<void> _save(DayLog log) async {
    await _repo.write(log);
    state = {...state, log.day: log};
  }

  Future<void> toggleTask(int day, TaskType t, bool value) =>
      _save(this.day(day).setTask(t, value));

  Future<void> setWeight(int day, double? weight) {
    final log = this.day(day);
    final updated = weight == null
        ? log.copyWith(clearWeight: true).setTask(TaskType.weighIn, false)
        : log.copyWith(weight: weight).setTask(TaskType.weighIn, true);
    return _save(updated);
  }

  Future<void> setWater(int day, int glasses, {required int targetGlasses}) {
    final clamped = glasses.clamp(0, 40).toInt();
    final log =
        this.day(day).copyWith(waterGlasses: clamped).setTask(TaskType.water, clamped >= targetGlasses);
    return _save(log);
  }

  Future<void> setMeal(int day, MealType m, MealStatus status) {
    var log = this.day(day).setMeal(m, status);
    final anyLogged =
        log.meals.values.any((s) => s == MealStatus.done || s == MealStatus.skipped);
    log = log.setTask(TaskType.meals, anyLogged);
    return _save(log);
  }

  Future<void> setMealNotes(int day, String notes) =>
      _save(this.day(day).copyWith(mealNotes: notes));

  Future<void> setProtein(int day, int grams, {required int target}) {
    final log = this
        .day(day)
        .copyWith(proteinGrams: grams.clamp(0, 500).toInt())
        .setTask(TaskType.protein, grams >= target);
    return _save(log);
  }

  Future<void> setRun(int day, RunLog run) {
    final log = this.day(day).copyWith(run: run).setTask(TaskType.workout, run.completed);
    return _save(log);
  }

  Future<void> setReflection(int day, Reflection r) =>
      _save(this.day(day).copyWith(reflection: r).setTask(TaskType.reflection, true));

  Future<void> setNumbness(int day, bool value) =>
      _save(this.day(day).copyWith(numbness: value));

  Future<void> setSleep(int day, {double? hours, int? quality}) {
    final done = (hours ?? this.day(day).sleepHours) != null;
    final log = this
        .day(day)
        .copyWith(sleepHours: hours, sleepQuality: quality)
        .setTask(TaskType.sleep, done);
    return _save(log);
  }

  Future<void> resetProgram() async {
    await _repo.resetAll();
    state = {};
  }
}

final logStoreProvider =
    StateNotifierProvider<LogStore, Map<int, DayLog>>((ref) {
  return LogStore(ref.watch(logRepositoryProvider));
});
