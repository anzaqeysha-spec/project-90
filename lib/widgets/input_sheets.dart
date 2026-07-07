import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import 'chip_selector.dart';
import 'primary_button.dart';

Future<T?> _showSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 4,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: child,
    ),
  );
}

/// Morning weigh-in. Returns the entered weight (kg), or null if cleared.
Future<double?> showWeightSheet(BuildContext context, {double? initial, required double anchor}) {
  double value = initial ?? anchor;
  return _showSheet<double?>(
    context,
    StatefulBuilder(
      builder: (context, setState) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Morning weigh-in',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('Same time each day, after waking.',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            Center(
              child: Text('${value.toStringAsFixed(1)} kg',
                  style: Theme.of(context).textTheme.displayMedium),
            ),
            const SizedBox(height: 8),
            Slider(
              value: value.clamp(40, 200).toDouble(),
              min: 40,
              max: 200,
              divisions: (200 - 40) * 10,
              activeColor: AppColors.brand,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                setState(() => value = double.parse(v.toStringAsFixed(1)));
              },
            ),
            Row(
              children: [
                _Nudge(label: '-0.1', onTap: () => setState(() => value = (value - 0.1).clamp(40, 200).toDouble())),
                const SizedBox(width: 10),
                _Nudge(label: '+0.1', onTap: () => setState(() => value = (value + 0.1).clamp(40, 200).toDouble())),
              ],
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Save weight',
              icon: Icons.check_rounded,
              onPressed: () => Navigator.pop(context, double.parse(value.toStringAsFixed(1))),
            ),
          ],
        );
      },
    ),
  );
}

/// Water counter (250 ml glasses). Returns the new glass count.
Future<int?> showWaterSheet(BuildContext context,
    {required int glasses, required int target}) {
  int value = glasses;
  return _showSheet<int>(
    context,
    StatefulBuilder(builder: (context, setState) {
      final liters = (value * 250 / 1000).toStringAsFixed(value * 250 % 1000 == 0 ? 0 : 2);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Water intake', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('Target ${(target * 250 / 1000).toStringAsFixed(0)} L · one glass = 250 ml',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Center(
            child: Column(children: [
              Text('$liters L', style: Theme.of(context).textTheme.displayMedium),
              Text('$value of $target glasses',
                  style: Theme.of(context).textTheme.bodyMedium),
            ]),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int i = 1; i <= target; i++)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => value = i);
                  },
                  child: Icon(
                    i <= value ? Icons.water_drop : Icons.water_drop_outlined,
                    color: i <= value ? AppColors.info : Theme.of(context).dividerColor,
                    size: 30,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(children: [
            _Nudge(label: '− glass', onTap: () => setState(() => value = (value - 1).clamp(0, 40).toInt())),
            const SizedBox(width: 10),
            _Nudge(label: '+ glass', onTap: () => setState(() => value = (value + 1).clamp(0, 40).toInt())),
          ]),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Save',
            gradient: AppColors.calmGradient,
            icon: Icons.check_rounded,
            onPressed: () => Navigator.pop(context, value),
          ),
        ],
      );
    }),
  );
}

/// Protein estimate in grams. Returns grams.
Future<int?> showProteinSheet(BuildContext context, {required int grams, required int target}) {
  int value = grams;
  const quick = [
    ('1 egg', 6),
    ('Tofu 100g', 8),
    ('Tempe 100g', 18),
    ('Fish 100g', 20),
    ('Chicken 100g', 23),
  ];
  return _showSheet<int>(
    context,
    StatefulBuilder(builder: (context, setState) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Protein target', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('Aim for ~$target g. Tap foods to add up.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Center(
            child: Text('$value g', style: Theme.of(context).textTheme.displayMedium),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, g) in quick)
                ActionChip(
                  label: Text('$label  +$g'),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() => value = (value + g).clamp(0, 500).toInt());
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(children: [
            _Nudge(label: 'Reset', onTap: () => setState(() => value = 0)),
            const SizedBox(width: 10),
            _Nudge(label: '+5 g', onTap: () => setState(() => value = (value + 5).clamp(0, 500).toInt())),
          ]),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Save protein',
            icon: Icons.check_rounded,
            onPressed: () => Navigator.pop(context, value),
          ),
        ],
      );
    }),
  );
}

class SleepResult {
  final double hours;
  final int quality;
  const SleepResult(this.hours, this.quality);
}

/// Sleep hours + quality. Returns a SleepResult.
Future<SleepResult?> showSleepSheet(BuildContext context,
    {double? hours, int? quality}) {
  double h = hours ?? 7;
  int q = quality ?? 3;
  return _showSheet<SleepResult>(
    context,
    StatefulBuilder(builder: (context, setState) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sleep', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('Consistent sleep helps weight, blood pressure & GERD.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Center(
            child: Text('${h.toStringAsFixed(1)} h',
                style: Theme.of(context).textTheme.displayMedium),
          ),
          Slider(
            value: h.clamp(3, 12).toDouble(),
            min: 3,
            max: 12,
            divisions: 18,
            activeColor: AppColors.brand,
            onChanged: (v) => setState(() => h = double.parse(v.toStringAsFixed(1))),
          ),
          const SizedBox(height: 12),
          Text('Quality', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ScoreSelector(value: q, onChanged: (v) => setState(() => q = v)),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Save sleep',
            gradient: AppColors.duskGradient,
            icon: Icons.check_rounded,
            onPressed: () => Navigator.pop(context, SleepResult(h, q)),
          ),
        ],
      );
    }),
  );
}

class _Nudge extends StatelessWidget {
  const _Nudge({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        child: Text(label),
      ),
    );
  }
}
