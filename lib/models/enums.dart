import 'package:flutter/material.dart';

/// The seven daily promises. Order here is the order shown on Today.
enum TaskType { weighIn, water, meals, protein, workout, sleep, reflection }

extension TaskTypeX on TaskType {
  String get id => name;

  String get title => switch (this) {
        TaskType.weighIn => 'Morning weigh-in',
        TaskType.water => 'Drink 3 liters',
        TaskType.meals => 'Log your meals',
        TaskType.protein => 'Hit protein target',
        TaskType.workout => "Today's movement",
        TaskType.sleep => 'Sleep before 23.00',
        TaskType.reflection => 'Evening reflection',
      };

  String get subtitle => switch (this) {
        TaskType.weighIn => 'Same time, after waking',
        TaskType.water => 'Small sips through the day',
        TaskType.meals => '5 small portions · GERD-friendly',
        TaskType.protein => 'Eggs, tempe, tofu, fish',
        TaskType.workout => 'Move your body today',
        TaskType.sleep => 'Wind down, screens off',
        TaskType.reflection => 'How did today feel?',
      };

  IconData get icon => switch (this) {
        TaskType.weighIn => Icons.monitor_weight_outlined,
        TaskType.water => Icons.water_drop_outlined,
        TaskType.meals => Icons.restaurant_outlined,
        TaskType.protein => Icons.egg_outlined,
        TaskType.workout => Icons.directions_walk_rounded,
        TaskType.sleep => Icons.bedtime_outlined,
        TaskType.reflection => Icons.self_improvement_outlined,
      };

  static TaskType fromId(String id) =>
      TaskType.values.firstWhere((e) => e.name == id, orElse: () => TaskType.weighIn);
}

enum MealType { breakfast, morningSnack, lunch, afternoonSnack, dinner }

extension MealTypeX on MealType {
  String get id => name;
  String get title => switch (this) {
        MealType.breakfast => 'Breakfast',
        MealType.morningSnack => 'Morning snack',
        MealType.lunch => 'Lunch',
        MealType.afternoonSnack => 'Afternoon snack',
        MealType.dinner => 'Dinner',
      };
  String get time => switch (this) {
        MealType.breakfast => '06:00',
        MealType.morningSnack => '09:30',
        MealType.lunch => '11:45',
        MealType.afternoonSnack => '15:45',
        MealType.dinner => '17:45',
      };
  static MealType fromId(String id) =>
      MealType.values.firstWhere((e) => e.name == id, orElse: () => MealType.breakfast);
}

enum MealStatus { pending, done, skipped }

extension MealStatusX on MealStatus {
  String get id => name;
  static MealStatus fromId(String? id) =>
      MealStatus.values.firstWhere((e) => e.name == id, orElse: () => MealStatus.pending);
}

enum RunEffort { easy, medium, hard }

extension RunEffortX on RunEffort {
  String get id => name;
  String get label => switch (this) {
        RunEffort.easy => 'Easy',
        RunEffort.medium => 'Medium',
        RunEffort.hard => 'Hard',
      };
  static RunEffort fromId(String? id) =>
      RunEffort.values.firstWhere((e) => e.name == id, orElse: () => RunEffort.medium);
}
