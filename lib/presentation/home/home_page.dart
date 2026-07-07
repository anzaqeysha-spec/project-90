import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/enums.dart';
import '../../providers/app_providers.dart';
import '../../providers/log_store.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/coach_bubble.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';

/// The "what should I do next" screen. Everything the user needs to win today,
/// in one glance.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final program = ref.watch(programProvider);
    final day = ref.watch(currentDayProvider);
    final plan = ref.watch(todayPlanProvider);
    final log = ref.watch(todayLogProvider);
    final stats = ref.watch(programStatsProvider);
    final coach = ref.watch(coachServiceProvider);
    final coachCtx = ref.watch(coachContextProvider);

    final done = log.completedTaskCount;
    final total = TaskType.values.length;
    final progress = done / total;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${Fmt.greeting()}, ${program.name} 👋',
                              style: Theme.of(context).textTheme.headlineMedium),
                          const SizedBox(height: 4),
                          Text('Day $day of ${program.durationDays}  ·  ${plan.phaseLabel}',
                              style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    _IconChip(
                      icon: Icons.settings_outlined,
                      onTap: () => context.push(Routes.settings),
                    ),
                  ],
                ),
              ),
            ),

            // Progress ring
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                child: Center(
                  child: ProgressRing(
                    progress: progress,
                    size: 210,
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$done/$total',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium!
                                .copyWith(fontSize: 46)),
                        Text(
                          done == total ? 'You won today 🎉' : 'tasks done',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: CoachBubble(message: coach.homeLine(coachCtx)),
              ),
            ),

            // Today's mission preview
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: SectionHeader(
                  "Today's mission",
                  subtitle: plan.exercise.isEmpty ? null : plan.exercise,
                  trailing: TextButton(
                    onPressed: () => context.go(Routes.today),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      for (final t in TaskType.values)
                        _MiniTaskRow(
                          task: t,
                          done: log.isDone(t),
                          onToggle: () => ref
                              .read(logStoreProvider.notifier)
                              .toggleTask(day, t, !log.isDone(t)),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Stat grid
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.55,
                  children: [
                    StatCard(
                      icon: Icons.local_fire_department_rounded,
                      value: '${stats.streak}',
                      label: 'Day streak',
                      tint: AppColors.accent,
                    ),
                    StatCard(
                      icon: Icons.monitor_weight_rounded,
                      value: Fmt.kg(stats.currentWeight ?? stats.startWeight),
                      label: 'Current weight',
                      tint: AppColors.info,
                      onTap: () => context.go(Routes.weight),
                    ),
                    StatCard(
                      icon: Icons.trending_down_rounded,
                      value: Fmt.kg(stats.weightLost <= 0 ? 0 : stats.weightLost),
                      label: 'Weight lost',
                      tint: AppColors.brand,
                      onTap: () => context.go(Routes.weight),
                    ),
                    StatCard(
                      icon: Icons.flag_rounded,
                      value: '${stats.daysRemaining}',
                      label: 'Days remaining',
                      tint: AppColors.brandSoft,
                    ),
                  ],
                ),
              ),
            ),

            // Quick actions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: SectionHeader('Jump to'),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _QuickAction(
                        icon: Icons.directions_run_rounded,
                        label: 'Run',
                        onTap: () => context.push(Routes.running)),
                    _QuickAction(
                        icon: Icons.restaurant_rounded,
                        label: 'Meals',
                        onTap: () => context.push(Routes.meal)),
                    _QuickAction(
                        icon: Icons.self_improvement_rounded,
                        label: 'Reflect',
                        onTap: () => context.push(Routes.reflection)),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                child: PrimaryButton(
                  label: done == total ? 'Review today' : "Start today's mission",
                  icon: done == total ? Icons.check_rounded : Icons.play_arrow_rounded,
                  onPressed: () => context.go(Routes.today),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTaskRow extends StatelessWidget {
  const _MiniTaskRow({required this.task, required this.done, required this.onToggle});
  final TaskType task;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: done ? const LinearGradient(colors: AppColors.brandGradient) : null,
                border: done
                    ? null
                    : Border.all(color: t.dividerColor.withOpacity(0.6), width: 2),
              ),
              child: done
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Icon(task.icon, size: 18, color: t.textTheme.bodySmall!.color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                task.title,
                style: t.textTheme.titleMedium!.copyWith(
                  color: done ? t.textTheme.bodySmall!.color : null,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Icon(icon, color: AppColors.brand, size: 26),
              const SizedBox(height: 8),
              Text(label, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconChip extends StatelessWidget {
  const _IconChip({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      borderRadius: 14,
      child: Icon(icon, size: 22),
    );
  }
}
