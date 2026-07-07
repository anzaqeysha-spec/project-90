import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/enums.dart';
import '../../providers/app_providers.dart';
import '../../providers/log_store.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';

/// Progress reframed as promises kept, not percentages. Calm, encouraging.
class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final program = ref.watch(programProvider);
    final logs = ref.watch(logStoreProvider);
    final stats = ref.watch(programStatsProvider);
    final coach = ref.watch(coachServiceProvider);
    final currentDay = ref.watch(currentDayProvider);

    final runsDone = logs.values.where((l) => l.run?.completed == true).length;
    final weekBars = _weeklyCompletion(logs, program.durationDays);
    final currentWeek = ((currentDay - 1) ~/ 7) + 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          // Promises hero
          AppCard(
            gradient: const LinearGradient(
              colors: AppColors.brandGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.handshake_rounded, color: Colors.white, size: 30),
                const SizedBox(height: 14),
                Text(coach.promisesLine(stats.keptPromises),
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall!
                        .copyWith(color: Colors.white, height: 1.3)),
                const SizedBox(height: 8),
                Text('Day $currentDay of ${program.durationDays} · Phase ${_phase(currentDay)}',
                    style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              StatCard(
                icon: Icons.local_fire_department_rounded,
                value: '${stats.streak}',
                label: 'Current streak',
                tint: AppColors.accent,
              ),
              StatCard(
                icon: Icons.event_available_rounded,
                value: '${stats.daysCompleted}',
                label: 'Days shown up',
                tint: AppColors.brand,
              ),
              StatCard(
                icon: Icons.percent_rounded,
                value: '${(stats.consistency * 100).round()}%',
                label: 'Consistency',
                tint: AppColors.info,
              ),
              StatCard(
                icon: Icons.directions_run_rounded,
                value: '$runsDone',
                label: 'Runs logged',
                tint: AppColors.brandSoft,
              ),
            ],
          ),

          const SizedBox(height: 24),
          const SectionHeader('Weekly rhythm', subtitle: 'Fully-won days each week'),
          AppCard(
            child: SizedBox(
              height: 150,
              child: _WeekBars(bars: weekBars, currentWeek: currentWeek),
            ),
          ),

          const SizedBox(height: 24),
          const SectionHeader('Body'),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: 'Weight lost',
                    value: Fmt.kg(stats.weightLost <= 0 ? 0 : stats.weightLost),
                    tint: AppColors.brand,
                  ),
                ),
                Container(width: 1, height: 44, color: Theme.of(context).dividerColor),
                Expanded(
                  child: _MiniStat(
                    label: 'To goal',
                    value: Fmt.kg(((stats.currentWeight ?? stats.startWeight) - stats.goalWeight)
                            .clamp(0, 999)
                        .toDouble()),
                    tint: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text('Foundation phase — the goal is showing up,\nnot a finish-line number.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }

  int _phase(int day) => day <= 30 ? 1 : (day <= 60 ? 2 : 3);

  List<int> _weeklyCompletion(Map logs, int durationDays) {
    final weeks = (durationDays / 7).ceil();
    final counts = List<int>.filled(weeks, 0);
    for (final entry in logs.entries) {
      final day = entry.key as int;
      final log = entry.value;
      final w = (day - 1) ~/ 7;
      if (w >= 0 && w < weeks && log.completedTaskCount == TaskType.values.length) {
        counts[w]++;
      }
    }
    return counts;
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.bars, required this.currentWeek});
  final List<int> bars;
  final int currentWeek;

  @override
  Widget build(BuildContext context) {
    final maxVal = 7;
    // Show up to the last 8 weeks around the current week for readability.
    final start = (currentWeek - 8).clamp(0, bars.length);
    final visible = bars.asMap().entries.where((e) => e.key >= start).toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final e in visible)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${e.value}',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: e.value / maxVal),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => Container(
                      height: 90 * v + 4,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: AppColors.brandGradient,
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('W${e.key + 1}',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontWeight: e.key + 1 == currentWeek
                              ? FontWeight.w800
                              : FontWeight.w500)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.tint});
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(color: tint)),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
