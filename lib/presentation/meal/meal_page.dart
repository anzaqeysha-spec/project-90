import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/enums.dart';
import '../../providers/app_providers.dart';
import '../../providers/log_store.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/coach_bubble.dart';
import '../../widgets/input_sheets.dart';
import '../../widgets/section_header.dart';

/// Frictionless manual meal logging. No calorie database, no food recognition.
class MealPage extends ConsumerWidget {
  const MealPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(currentDayProvider);
    final program = ref.watch(programProvider);
    final log = ref.watch(dayLogProvider(day));
    final store = ref.read(logStoreProvider.notifier);
    final waterTarget = ref.watch(waterTargetGlassesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Meals')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const CoachBubble(
            title: 'GERD-friendly',
            message: '5 small portions beat 3 big ones. Steamed, low-salt, low-oil — and no lying down for 2–3 hours after eating.',
            gradient: AppColors.calmGradient,
          ),
          const SizedBox(height: 24),
          const SectionHeader('Meals'),
          for (final m in MealType.values)
            _MealTile(
              meal: m,
              status: log.mealStatus(m),
              onDone: () => store.setMeal(day, m, MealStatus.done),
              onSkip: () => store.setMeal(day, m, MealStatus.skipped),
            ),
          const SizedBox(height: 20),
          const SectionHeader('Protein & water'),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: Icons.egg_outlined,
                  tint: AppColors.brand,
                  value: '${log.proteinGrams} g',
                  label: 'Protein · target ${program.proteinTargetGrams} g',
                  onTap: () async {
                    final p = await showProteinSheet(context,
                        grams: log.proteinGrams, target: program.proteinTargetGrams);
                    if (p != null) store.setProtein(day, p, target: program.proteinTargetGrams);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  icon: Icons.water_drop_outlined,
                  tint: AppColors.info,
                  value: Fmt.liters(log.waterGlasses),
                  label: 'Water · target ${(waterTarget * 250 / 1000).toStringAsFixed(0)} L',
                  onTap: () async {
                    final g = await showWaterSheet(context,
                        glasses: log.waterGlasses, target: waterTarget);
                    if (g != null) store.setWater(day, g, targetGlasses: waterTarget);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader('Notes'),
          AppCard(
            child: TextFormField(
              initialValue: log.mealNotes,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'What did you eat? Any triggers to remember?',
                border: InputBorder.none,
              ),
              onChanged: (v) => store.setMealNotes(day, v),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealTile extends StatelessWidget {
  const _MealTile({
    required this.meal,
    required this.status,
    required this.onDone,
    required this.onSkip,
  });

  final MealType meal;
  final MealStatus status;
  final VoidCallback onDone;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final done = status == MealStatus.done;
    final skipped = status == MealStatus.skipped;

    Color? tileColor;
    if (done) tileColor = AppColors.brand.withOpacity(0.1);
    if (skipped) tileColor = t.textTheme.bodySmall!.color!.withOpacity(0.06);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        color: tileColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.time, style: t.textTheme.bodySmall),
                const SizedBox(height: 2),
                SizedBox(
                  width: 90,
                  child: Text(meal.title, style: t.textTheme.titleMedium),
                ),
              ],
            ),
            const Spacer(),
            _StatusButton(
              icon: Icons.check_rounded,
              active: done,
              activeColor: AppColors.brand,
              onTap: () {
                HapticFeedback.selectionClick();
                onDone();
              },
            ),
            const SizedBox(width: 8),
            _StatusButton(
              icon: Icons.remove_rounded,
              active: skipped,
              activeColor: t.textTheme.bodySmall!.color!,
              onTap: () {
                HapticFeedback.selectionClick();
                onSkip();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: active ? activeColor : Theme.of(context).dividerColor,
            width: 1.5,
          ),
        ),
        child: Icon(icon,
            size: 20,
            color: active ? Colors.white : Theme.of(context).textTheme.bodySmall!.color),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.tint,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: tint),
          const SizedBox(height: 12),
          Text(value, style: t.textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(label, style: t.textTheme.bodySmall),
        ],
      ),
    );
  }
}
