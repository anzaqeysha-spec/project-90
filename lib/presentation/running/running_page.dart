import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/strava_launcher.dart';
import '../../models/daily_plan.dart';
import '../../models/enums.dart';
import '../../models/run_log.dart';
import '../../providers/app_providers.dart';
import '../../providers/log_store.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/chip_selector.dart';
import '../../widgets/coach_bubble.dart';
import '../../widgets/primary_button.dart';

/// Running is intentionally simple: today's plan, one big Strava button, then a
/// short "did you finish?" flow.
class RunningPage extends ConsumerStatefulWidget {
  const RunningPage({super.key});

  @override
  ConsumerState<RunningPage> createState() => _RunningPageState();
}

class _RunningPageState extends ConsumerState<RunningPage> {
  final _launcher = const StravaLauncher();
  bool _showLog = false;

  double _distance = 1.0;
  int _duration = 30;
  RunEffort _effort = RunEffort.medium;
  final _notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    final log = ref.read(todayLogProvider);
    final plan = ref.read(todayPlanProvider);
    if (log.run != null) {
      _distance = log.run!.distanceKm > 0 ? log.run!.distanceKm : 1.0;
      _duration = log.run!.durationMin > 0 ? log.run!.durationMin : plan.durationMin;
      _effort = log.run!.effort;
      _notes.text = log.run!.notes;
    } else {
      _duration = plan.durationMin == 0 ? 30 : plan.durationMin;
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _openStrava() async {
    HapticFeedback.mediumImpact();
    final ok = await _launcher.open();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Strava. Is it installed?')),
      );
    }
  }

  void _saveRun(int day, bool completed) {
    final run = RunLog(
      completed: completed,
      distanceKm: completed ? _distance : 0,
      durationMin: completed ? _duration : 0,
      effort: _effort,
      notes: _notes.text.trim(),
    );
    ref.read(logStoreProvider.notifier).setRun(day, run);
    final coach = ref.read(coachServiceProvider);
    final plan = ref.read(todayPlanProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(coach.runLine(completed: completed, plan: plan))),
      );
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final day = ref.watch(currentDayProvider);
    final plan = ref.watch(todayPlanProvider);
    final log = ref.watch(todayLogProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Running')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          _PlanCard(plan: plan),
          const SizedBox(height: 16),
          if (plan.notes.isNotEmpty)
            CoachBubble(title: 'Note', message: plan.notes, gradient: AppColors.calmGradient),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Open Strava',
            icon: Icons.directions_run_rounded,
            gradient: const [Color(0xFFFC5200), Color(0xFFE34402)],
            onPressed: _openStrava,
          ),
          const SizedBox(height: 12),
          Text('We just open the app — no account linking, nothing tracked here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 28),
          if (log.run?.completed == true && !_showLog)
            _DoneBanner(run: log.run!, onEdit: () => setState(() => _showLog = true))
          else if (!_showLog)
            _AskFinished(
              onYes: () => setState(() => _showLog = true),
              onNot: () => _saveRun(day, false),
            )
          else
            _LogForm(
              distance: _distance,
              duration: _duration,
              effort: _effort,
              notesController: _notes,
              onDistance: (v) => setState(() => _distance = v),
              onDuration: (v) => setState(() => _duration = v),
              onEffort: (v) => setState(() => _effort = v),
              onSave: () => _saveRun(day, true),
            ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});
  final DailyPlan plan;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: const LinearGradient(
        colors: AppColors.brandGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(plan.phaseLabel,
                  style: const TextStyle(
                      color: Colors.white70, fontWeight: FontWeight.w700, fontSize: 13)),
              const Spacer(),
              const Icon(Icons.directions_walk_rounded, color: Colors.white70),
            ],
          ),
          const SizedBox(height: 14),
          Text(plan.exercise,
              style: const TextStyle(
                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.2)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text('${plan.durationMin} min',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AskFinished extends StatelessWidget {
  const _AskFinished({required this.onYes, required this.onNot});
  final VoidCallback onYes;
  final VoidCallback onNot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Did you finish today's run?",
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(label: 'Yes', icon: Icons.check_rounded, onPressed: onYes),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: onNot,
                child: const Text('Not yet'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LogForm extends StatelessWidget {
  const _LogForm({
    required this.distance,
    required this.duration,
    required this.effort,
    required this.notesController,
    required this.onDistance,
    required this.onDuration,
    required this.onEffort,
    required this.onSave,
  });

  final double distance;
  final int duration;
  final RunEffort effort;
  final TextEditingController notesController;
  final ValueChanged<double> onDistance;
  final ValueChanged<int> onDuration;
  final ValueChanged<RunEffort> onEffort;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Log your session', style: t.textTheme.titleLarge),
          const SizedBox(height: 20),
          Text('Distance', style: t.textTheme.titleMedium),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: distance.clamp(0, 10).toDouble(),
                  min: 0,
                  max: 10,
                  divisions: 100,
                  activeColor: AppColors.brand,
                  onChanged: (v) => onDistance(double.parse(v.toStringAsFixed(1))),
                ),
              ),
              SizedBox(
                width: 66,
                child: Text('${distance.toStringAsFixed(1)} km',
                    textAlign: TextAlign.end, style: t.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Duration', style: t.textTheme.titleMedium),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: duration.clamp(0, 120).toDouble(),
                  min: 0,
                  max: 120,
                  divisions: 120,
                  activeColor: AppColors.brand,
                  onChanged: (v) => onDuration(v.round()),
                ),
              ),
              SizedBox(
                width: 66,
                child: Text('$duration min',
                    textAlign: TextAlign.end, style: t.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('How difficult was it?', style: t.textTheme.titleMedium),
          const SizedBox(height: 10),
          ChipSelector<RunEffort>(
            options: RunEffort.values,
            labelOf: (e) => e.label,
            selected: effort,
            onSelected: onEffort,
          ),
          const SizedBox(height: 18),
          TextField(
            controller: notesController,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'Optional notes (how did it feel?)',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Save run', icon: Icons.check_rounded, onPressed: onSave),
        ],
      ),
    );
  }
}

class _DoneBanner extends StatelessWidget {
  const _DoneBanner({required this.run, required this.onEdit});
  final RunLog run;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.brand.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.check_rounded, color: AppColors.brand),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Session logged', style: t.textTheme.titleMedium),
                Text(
                  '${run.distanceKm.toStringAsFixed(1)} km · ${run.durationMin} min · ${run.effort.label}',
                  style: t.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: const Text('Edit')),
        ],
      ),
    );
  }
}
