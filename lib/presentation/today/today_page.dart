import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/day_log.dart';
import '../../models/enums.dart';
import '../../providers/app_providers.dart';
import '../../providers/log_store.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/coach_bubble.dart';
import '../../widgets/input_sheets.dart';
import '../../widgets/mission_task_tile.dart';

/// The daily checklist. Completing every task triggers confetti + "You won."
class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  late final ConfettiController _confetti;
  bool _wasAllDone = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _wasAllDone = ref.read(todayLogProvider).allTasksDone;
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _celebrateIfJustWon(DayLog log) {
    final all = log.allTasksDone;
    if (all && !_wasAllDone) {
      // Defer to after this frame — never drive the controller during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _confetti.play();
          HapticFeedback.heavyImpact();
        }
      });
    }
    _wasAllDone = all;
  }

  Future<void> _handleTap(TaskType task, int day, DayLog log) async {
    final store = ref.read(logStoreProvider.notifier);
    final program = ref.read(programProvider);

    switch (task) {
      case TaskType.weighIn:
        final w = await showWeightSheet(context,
            initial: log.weight,
            anchor: log.weight ?? ref.read(programStatsProvider).currentWeight ?? program.startWeight);
        if (w != null) store.setWeight(day, w);
      case TaskType.water:
        final g = await showWaterSheet(context,
            glasses: log.waterGlasses, target: ref.read(waterTargetGlassesProvider));
        if (g != null) {
          store.setWater(day, g, targetGlasses: ref.read(waterTargetGlassesProvider));
        }
      case TaskType.protein:
        final p = await showProteinSheet(context,
            grams: log.proteinGrams, target: program.proteinTargetGrams);
        if (p != null) store.setProtein(day, p, target: program.proteinTargetGrams);
      case TaskType.sleep:
        final s = await showSleepSheet(context,
            hours: log.sleepHours, quality: log.sleepQuality);
        if (s != null) store.setSleep(day, hours: s.hours, quality: s.quality);
      case TaskType.meals:
        if (mounted) context.push(Routes.meal);
      case TaskType.workout:
        if (mounted) context.push(Routes.running);
      case TaskType.reflection:
        if (mounted) context.push(Routes.reflection);
    }
  }

  String? _trailingFor(TaskType t, DayLog log) => switch (t) {
        TaskType.weighIn => log.weight == null ? null : Fmt.kg(log.weight),
        TaskType.water => log.waterGlasses == 0 ? null : Fmt.liters(log.waterGlasses),
        TaskType.protein => log.proteinGrams == 0 ? null : '${log.proteinGrams} g',
        TaskType.sleep => log.sleepHours == null ? null : '${log.sleepHours!.toStringAsFixed(1)} h',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final day = ref.watch(currentDayProvider);
    final plan = ref.watch(todayPlanProvider);
    final log = ref.watch(todayLogProvider);
    final coach = ref.watch(coachServiceProvider);
    final coachCtx = ref.watch(coachContextProvider);

    _celebrateIfJustWon(log);

    final done = log.completedTaskCount;
    final total = TaskType.values.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('$done/$total',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: done == total ? AppColors.brand : null)),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              Text('Day $day · ${plan.weekday}',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 14),
              if (log.allTasksDone)
                _WonCard(message: coach.wonTodayLine(coachCtx))
              else
                CoachBubble(message: coach.homeLine(coachCtx)),
              const SizedBox(height: 20),
              for (final task in TaskType.values)
                MissionTaskTile(
                  icon: task.icon,
                  title: task.title,
                  subtitle: task == TaskType.workout && plan.exercise.isNotEmpty
                      ? '${plan.exercise} · ${plan.durationMin} min'
                      : task.subtitle,
                  done: log.isDone(task),
                  trailing: _trailingBadge(_trailingFor(task, log)),
                  onToggle: (v) => ref
                      .read(logStoreProvider.notifier)
                      .toggleTask(day, task, v),
                  onTapBody: () => _handleTap(task, day, log),
                ),
              const SizedBox(height: 8),
              _healthNote(coach, plan, log),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.05,
              numberOfParticles: 24,
              maxBlastForce: 24,
              minBlastForce: 8,
              gravity: 0.25,
              colors: const [
                AppColors.brand,
                AppColors.brandSoft,
                AppColors.accent,
                AppColors.info,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget? _trailingBadge(String? text) {
    if (text == null) return null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.brand.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text,
          style: const TextStyle(
              color: AppColors.brandDeep, fontWeight: FontWeight.w700, fontSize: 12.5)),
    );
  }

  Widget _healthNote(coach, plan, log) {
    final note = coach.healthNote(plan, log);
    if (note == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.favorite_border_rounded, size: 18, color: AppColors.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(note,
                style: Theme.of(context).textTheme.bodySmall!.copyWith(height: 1.4)),
          ),
        ],
      ),
    );
  }
}

class _WonCard extends StatelessWidget {
  const _WonCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.brandGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: AppColors.brand.withOpacity(0.35), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🎉', style: TextStyle(fontSize: 26)),
              const SizedBox(width: 10),
              Text('You won today.',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall!
                      .copyWith(color: Colors.white)),
            ],
          ),
          const SizedBox(height: 8),
          Text(message,
              style: const TextStyle(
                  color: Colors.white, fontSize: 15, height: 1.4, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
