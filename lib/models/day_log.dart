import 'enums.dart';
import 'reflection.dart';
import 'run_log.dart';

/// Everything the user records for one day. Persisted as a plain Map in Hive
/// (keyed by day number) so no code-generated adapters are needed — the app
/// stays fully buildable without build_runner.
class DayLog {
  final int day;
  final Map<TaskType, bool> tasks;
  final double? weight;
  final int waterGlasses; // 250 ml each
  final Map<MealType, MealStatus> meals;
  final String mealNotes;
  final int proteinGrams;
  final RunLog? run;
  final Reflection? reflection;
  final bool numbness; // "kebas/kesemutan" — flagged for the doctor
  final double? sleepHours;
  final int? sleepQuality; // 1..5

  const DayLog({
    required this.day,
    this.tasks = const {},
    this.weight,
    this.waterGlasses = 0,
    this.meals = const {},
    this.mealNotes = '',
    this.proteinGrams = 0,
    this.run,
    this.reflection,
    this.numbness = false,
    this.sleepHours,
    this.sleepQuality,
  });

  factory DayLog.empty(int day) => DayLog(day: day);

  bool isDone(TaskType t) => tasks[t] ?? false;
  MealStatus mealStatus(MealType m) => meals[m] ?? MealStatus.pending;

  int get completedTaskCount => TaskType.values.where(isDone).length;
  bool get allTasksDone => completedTaskCount == TaskType.values.length;

  DayLog copyWith({
    Map<TaskType, bool>? tasks,
    double? weight,
    bool clearWeight = false,
    int? waterGlasses,
    Map<MealType, MealStatus>? meals,
    String? mealNotes,
    int? proteinGrams,
    RunLog? run,
    Reflection? reflection,
    bool? numbness,
    double? sleepHours,
    int? sleepQuality,
  }) =>
      DayLog(
        day: day,
        tasks: tasks ?? this.tasks,
        weight: clearWeight ? null : (weight ?? this.weight),
        waterGlasses: waterGlasses ?? this.waterGlasses,
        meals: meals ?? this.meals,
        mealNotes: mealNotes ?? this.mealNotes,
        proteinGrams: proteinGrams ?? this.proteinGrams,
        run: run ?? this.run,
        reflection: reflection ?? this.reflection,
        numbness: numbness ?? this.numbness,
        sleepHours: sleepHours ?? this.sleepHours,
        sleepQuality: sleepQuality ?? this.sleepQuality,
      );

  DayLog setTask(TaskType t, bool value) {
    final next = Map<TaskType, bool>.from(tasks)..[t] = value;
    return copyWith(tasks: next);
  }

  DayLog setMeal(MealType m, MealStatus status) {
    final next = Map<MealType, MealStatus>.from(meals)..[m] = status;
    return copyWith(meals: next);
  }

  Map<String, dynamic> toMap() => {
        'day': day,
        'tasks': {for (final e in tasks.entries) e.key.id: e.value},
        'weight': weight,
        'waterGlasses': waterGlasses,
        'meals': {for (final e in meals.entries) e.key.id: e.value.id},
        'mealNotes': mealNotes,
        'proteinGrams': proteinGrams,
        'run': run?.toMap(),
        'reflection': reflection?.toMap(),
        'numbness': numbness,
        'sleepHours': sleepHours,
        'sleepQuality': sleepQuality,
      };

  factory DayLog.fromMap(Map map) {
    final rawTasks = (map['tasks'] as Map?) ?? {};
    final rawMeals = (map['meals'] as Map?) ?? {};
    return DayLog(
      day: (map['day'] as num).toInt(),
      tasks: {
        for (final e in rawTasks.entries)
          TaskTypeX.fromId(e.key as String): e.value as bool,
      },
      weight: (map['weight'] as num?)?.toDouble(),
      waterGlasses: (map['waterGlasses'] as num?)?.toInt() ?? 0,
      meals: {
        for (final e in rawMeals.entries)
          MealTypeX.fromId(e.key as String): MealStatusX.fromId(e.value as String?),
      },
      mealNotes: map['mealNotes'] as String? ?? '',
      proteinGrams: (map['proteinGrams'] as num?)?.toInt() ?? 0,
      run: map['run'] == null ? null : RunLog.fromMap(map['run'] as Map),
      reflection:
          map['reflection'] == null ? null : Reflection.fromMap(map['reflection'] as Map),
      numbness: map['numbness'] as bool? ?? false,
      sleepHours: (map['sleepHours'] as num?)?.toDouble(),
      sleepQuality: (map['sleepQuality'] as num?)?.toInt(),
    );
  }
}
