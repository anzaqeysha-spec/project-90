import 'package:flutter_test/flutter_test.dart';
import 'package:project_90/models/day_log.dart';
import 'package:project_90/models/enums.dart';
import 'package:project_90/models/reflection.dart';
import 'package:project_90/models/run_log.dart';

void main() {
  group('DayLog', () {
    test('round-trips through toMap/fromMap losslessly', () {
      final log = DayLog.empty(23)
          .setTask(TaskType.weighIn, true)
          .setTask(TaskType.water, true)
          .copyWith(
            weight: 103.4,
            waterGlasses: 12,
            proteinGrams: 95,
            numbness: true,
            sleepHours: 6.5,
            sleepQuality: 4,
            run: const RunLog(
              completed: true,
              distanceKm: 2.1,
              durationMin: 28,
              effort: RunEffort.medium,
              notes: 'felt ok',
            ),
            reflection: const Reflection(energy: 4, mood: 5, motivation: 3, challenge: 'busy day'),
          )
          .setMeal(MealType.breakfast, MealStatus.done)
          .setMeal(MealType.dinner, MealStatus.skipped);

      final restored = DayLog.fromMap(log.toMap());

      expect(restored.day, 23);
      expect(restored.weight, 103.4);
      expect(restored.waterGlasses, 12);
      expect(restored.proteinGrams, 95);
      expect(restored.numbness, true);
      expect(restored.sleepHours, 6.5);
      expect(restored.sleepQuality, 4);
      expect(restored.isDone(TaskType.weighIn), true);
      expect(restored.isDone(TaskType.water), true);
      expect(restored.isDone(TaskType.sleep), false);
      expect(restored.mealStatus(MealType.breakfast), MealStatus.done);
      expect(restored.mealStatus(MealType.dinner), MealStatus.skipped);
      expect(restored.run?.distanceKm, 2.1);
      expect(restored.run?.effort, RunEffort.medium);
      expect(restored.reflection?.mood, 5);
    });

    test('allTasksDone only when every task is complete', () {
      var log = DayLog.empty(1);
      for (final t in TaskType.values) {
        expect(log.allTasksDone, false);
        log = log.setTask(t, true);
      }
      expect(log.allTasksDone, true);
      expect(log.completedTaskCount, TaskType.values.length);
    });
  });
}
