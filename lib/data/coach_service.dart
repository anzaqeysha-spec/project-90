import 'dart:math';
import '../models/daily_plan.dart';
import '../models/day_log.dart';
import '../models/reflection.dart';

/// Snapshot the coach reasons over. Nothing here leaves the device.
class CoachContext {
  final DailyPlan plan;
  final DayLog today;
  final int streak;
  final int daysRemaining;
  final double? weightDeltaToday; // vs previous weigh-in (kg, +up/-down)
  final double? weightLostTotal; // start - current
  final int keptPromises; // total completed tasks across program

  const CoachContext({
    required this.plan,
    required this.today,
    required this.streak,
    required this.daysRemaining,
    required this.weightDeltaToday,
    required this.weightLostTotal,
    required this.keptPromises,
  });
}

/// A disciplined-but-supportive coach. Concise. Never shames. Never
/// exaggerates. All logic is local and deterministic (a stable seed per day
/// keeps the tone from flickering on rebuilds).
class CoachService {
  const CoachService();

  Random _rng(int salt) => Random(salt * 7919 + 13);
  String _pick(List<String> options, int salt) =>
      options[_rng(salt).nextInt(options.length)];

  /// The single line shown on Home. Picks the most relevant nudge.
  String homeLine(CoachContext c) {
    final done = c.today.completedTaskCount;

    if (c.today.allTasksDone) {
      return _pick([
        'Every promise kept today. Your future self is watching — and smiling.',
        'A clean sweep. This is exactly how 90 days are won.',
        'Done. Rest well; consistency like this compounds.',
      ], c.plan.day);
    }
    if (done == 0) {
      return _pick([
        "A fresh day. Let's win it one small task at a time.",
        'Start with the weigh-in. Momentum follows the first step.',
        "You don't need a perfect day — just the next honest one.",
      ], c.plan.day);
    }
    if (done >= 5) {
      return "Almost there — ${_remaining(c)} left. Close it out.";
    }
    // A weight nudge occasionally, otherwise encouragement.
    if (c.weightDeltaToday != null && c.weightDeltaToday! > 0.2) {
      return 'The scale ticked up — that is water and food, not fat. Trust the trend.';
    }
    return _pick([
      "Good start. Keep the promises small and the streak alive.",
      "You're moving. $done down, ${_remaining(c)} to go.",
      "One task at a time. That's the whole method.",
    ], c.plan.day);
  }

  String _remaining(CoachContext c) {
    final n = 7 - c.today.completedTaskCount;
    return n == 1 ? '1 task' : '$n tasks';
  }

  /// Shown when the whole checklist is complete.
  String wonTodayLine(CoachContext c) => _pick([
        'That is discipline, quietly done.',
        'Excellent consistency. Your future self will thank you.',
        'You showed up fully today. That is the whole game.',
      ], c.plan.day + 3);

  /// After the run screen — reacts to whether the run happened.
  String runLine({required bool completed, required DailyPlan plan}) {
    if (completed) {
      return plan.isRunning
          ? _pick([
              'Logged. Foundation laid, brick by brick.',
              'Nice work out there. Recovery is part of the training too.',
            ], plan.day)
          : 'Movement done. Even gentle days keep the engine warm.';
    }
    return _pick([
      "Missing one day isn't failure. Let's get back tomorrow.",
      'No guilt. Note how you feel and reset for the next session.',
      'Rest if your body asked for it. Show up again tomorrow.',
    ], plan.day + 1);
  }

  /// Weight-page insight — trend over today's number.
  String weightInsight({
    required double? lostTotal,
    required double? deltaToday,
    required double? weeklyDelta,
  }) {
    if (lostTotal != null && lostTotal >= 0.5) {
      final s = lostTotal.toStringAsFixed(1);
      return "You've lost $s kg since day one. Stay consistent.";
    }
    if (deltaToday != null && deltaToday > 0.2) {
      return 'Daily weight fluctuates. Focus on trends, not today\'s number.';
    }
    if (weeklyDelta != null && weeklyDelta < -0.1) {
      return 'The weekly average is drifting down. Exactly what we want.';
    }
    return 'Log daily, same time. The line matters more than any single dot.';
  }

  /// Encouraging response to the nightly reflection.
  String reflectionResponse(Reflection r) {
    if (r.motivation <= 2 || r.energy <= 2) {
      return _pick([
        'Low days are part of the plan. You still showed up — that counts.',
        'Be gentle with yourself tonight. Sleep, then reset tomorrow.',
        'Energy comes and goes. Consistency is what carries you.',
      ], r.energy + r.motivation);
    }
    if (r.average >= 4) {
      return _pick([
        'Great state to be in. Ride this momentum into tomorrow.',
        'You sound strong today. Bank it — the hard days will borrow from it.',
      ], r.mood + r.energy);
    }
    return _pick([
      'Steady day. Steady days build steady results.',
      'Noted. Rest well and keep the streak breathing.',
    ], r.mood + r.motivation);
  }

  /// A one-line health nudge tuned to the user's real conditions.
  String? healthNote(DailyPlan plan, DayLog log) {
    if (log.numbness) {
      return 'You flagged numbness. Keep the note — it matters for your doctor.';
    }
    if (plan.notes.toLowerCase().contains('napas')) {
      return 'Breathe out on effort — never hold your breath (blood pressure).';
    }
    if (plan.isRunning && plan.phase >= 2) {
      return 'Dizzy or chest-tight? Stop and walk. Progress, not proof.';
    }
    return null;
  }

  /// Progress-page headline — promises, not percentages.
  String promisesLine(int keptPromises) {
    if (keptPromises == 0) return 'Your first promise is waiting to be kept.';
    return 'You have already kept $keptPromises promises to yourself.';
  }

  /// The quick prompts offered on the Coach screen.
  List<CoachPrompt> prompts() => const [
        CoachPrompt('checkin', 'How am I doing?'),
        CoachPrompt('skipped_run', 'I skipped my run'),
        CoachPrompt('unmotivated', "I feel unmotivated"),
        CoachPrompt('weight_up', 'The scale went up'),
        CoachPrompt('craving', "I'm craving junk food"),
        CoachPrompt('tired', "I'm exhausted today"),
      ];

  /// Local, rule-based conversational reply. Disciplined, supportive, concise.
  String reply(String intent, CoachContext c) {
    switch (intent) {
      case 'checkin':
        final parts = <String>[];
        parts.add(promisesLine(c.keptPromises));
        if (c.streak > 0) parts.add('Streak: ${c.streak} day${c.streak == 1 ? '' : 's'}.');
        if ((c.weightLostTotal ?? 0) >= 0.5) {
          parts.add("Down ${c.weightLostTotal!.toStringAsFixed(1)} kg so far.");
        }
        parts.add('${c.daysRemaining} days left in the foundation. Keep it boring and steady.');
        return parts.join(' ');
      case 'skipped_run':
        return "Missing one day isn't failure — it's data. Note how your body felt, "
            'then put on your shoes tomorrow. The plan survives one gap; it does not survive quitting.';
      case 'unmotivated':
        return "Motivation is a visitor, not a foundation. You don't need to feel like it — "
            'you need to do the smallest next thing. Weigh in. Drink one glass of water. Start there.';
      case 'weight_up':
        return 'Daily weight fluctuates with water, salt, and food in transit. '
            'One high number means almost nothing. Watch the weekly line, not the morning dot.';
      case 'craving':
        return 'Cravings pass in about 15 minutes. Drink water, have some boiled egg or fruit, '
            'and remember: low-salt and no fried food protect your blood pressure and GERD too.';
      case 'tired':
        return 'Then rest — properly. Skip the hard set, keep the gentle walk if you can, '
            'and protect your sleep tonight. Recovery is training, not a break from it.';
      default:
        return homeLine(c);
    }
  }
}

/// A tappable coaching prompt.
class CoachPrompt {
  final String intent;
  final String label;
  const CoachPrompt(this.intent, this.label);
}
