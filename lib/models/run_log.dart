import 'enums.dart';

/// A completed (or explicitly skipped) run for a day.
class RunLog {
  final bool completed;
  final double distanceKm;
  final int durationMin;
  final RunEffort effort;
  final String notes;

  const RunLog({
    this.completed = false,
    this.distanceKm = 0,
    this.durationMin = 0,
    this.effort = RunEffort.medium,
    this.notes = '',
  });

  RunLog copyWith({
    bool? completed,
    double? distanceKm,
    int? durationMin,
    RunEffort? effort,
    String? notes,
  }) =>
      RunLog(
        completed: completed ?? this.completed,
        distanceKm: distanceKm ?? this.distanceKm,
        durationMin: durationMin ?? this.durationMin,
        effort: effort ?? this.effort,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toMap() => {
        'completed': completed,
        'distanceKm': distanceKm,
        'durationMin': durationMin,
        'effort': effort.id,
        'notes': notes,
      };

  factory RunLog.fromMap(Map map) => RunLog(
        completed: map['completed'] as bool? ?? false,
        distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
        durationMin: (map['durationMin'] as num?)?.toInt() ?? 0,
        effort: RunEffortX.fromId(map['effort'] as String?),
        notes: map['notes'] as String? ?? '',
      );
}
