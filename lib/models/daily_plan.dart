/// The coach's prescription for a single day, loaded from the bundled
/// 90-day program asset. Immutable — this is the plan, not the user's log.
class DailyPlan {
  final int day; // 1..90
  final DateTime date;
  final int week;
  final int phase; // 1, 2, 3
  final String weekday; // Indonesian weekday label
  final String exercise;
  final int durationMin;
  final String notes;
  final bool isRunning; // walk/jog/long-walk day → surfaced on Running page
  final int? juz; // daily murajaah rotation
  final int? book; // reading target index
  final bool market; // fresh-market shopping day (no fridge)
  final bool fuel; // refuel motorbike
  final String special;

  const DailyPlan({
    required this.day,
    required this.date,
    required this.week,
    required this.phase,
    required this.weekday,
    required this.exercise,
    required this.durationMin,
    required this.notes,
    required this.isRunning,
    required this.juz,
    required this.book,
    required this.market,
    required this.fuel,
    required this.special,
  });

  String get phaseLabel => switch (phase) {
        1 => 'Phase 1 · Foundation',
        2 => 'Phase 2 · Walk–Jog',
        3 => 'Phase 3 · Build',
        _ => 'Phase $phase',
      };

  factory DailyPlan.fromJson(Map<String, dynamic> j) => DailyPlan(
        day: j['day'] as int,
        date: DateTime.parse(j['date'] as String),
        week: (j['week'] as num?)?.toInt() ?? 1,
        phase: (j['phase'] as num?)?.toInt() ?? 1,
        weekday: j['weekday'] as String? ?? '',
        exercise: j['exercise'] as String? ?? '',
        durationMin: (j['durationMin'] as num?)?.toInt() ?? 0,
        notes: j['notes'] as String? ?? '',
        isRunning: j['isRunning'] as bool? ?? false,
        juz: (j['juz'] as num?)?.toInt(),
        book: (j['book'] as num?)?.toInt(),
        market: j['market'] as bool? ?? false,
        fuel: j['fuel'] as bool? ?? false,
        special: j['special'] as String? ?? '',
      );
}

/// The full program envelope (targets + 90 daily plans).
class Program {
  final String name;
  final DateTime startDate;
  final int durationDays;
  final double startWeight;
  final double goalWeight;
  final double heightCm;
  final double waterTargetLiters;
  final int proteinTargetGrams;
  final List<DailyPlan> days;

  const Program({
    required this.name,
    required this.startDate,
    required this.durationDays,
    required this.startWeight,
    required this.goalWeight,
    required this.heightCm,
    required this.waterTargetLiters,
    required this.proteinTargetGrams,
    required this.days,
  });

  DailyPlan planForDay(int day) {
    final clamped = day.clamp(1, durationDays);
    return days.firstWhere((d) => d.day == clamped, orElse: () => days.first);
  }

  factory Program.fromJson(Map<String, dynamic> j) => Program(
        name: j['name'] as String? ?? 'Friend',
        startDate: DateTime.parse(j['startDate'] as String),
        durationDays: (j['durationDays'] as num?)?.toInt() ?? 90,
        startWeight: (j['startWeight'] as num).toDouble(),
        goalWeight: (j['goalWeight'] as num).toDouble(),
        heightCm: (j['heightCm'] as num).toDouble(),
        waterTargetLiters: (j['waterTargetLiters'] as num?)?.toDouble() ?? 3.0,
        proteinTargetGrams: (j['proteinTargetGrams'] as num?)?.toInt() ?? 90,
        days: (j['days'] as List)
            .map((e) => DailyPlan.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
