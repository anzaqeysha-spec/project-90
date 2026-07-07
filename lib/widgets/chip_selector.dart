import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';

/// A pill-group single-select (e.g. Easy / Medium / Hard).
class ChipSelector<T> extends StatelessWidget {
  const ChipSelector({
    super.key,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    this.tint = AppColors.brand,
  });

  final List<T> options;
  final String Function(T) labelOf;
  final T? selected;
  final ValueChanged<T> onSelected;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        for (final o in options)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: o == options.last ? 0 : 8),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(o);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected == o
                        ? tint
                        : (isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected == o ? tint : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    labelOf(o),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected == o
                          ? Colors.white
                          : Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A 1..5 score selector used for energy / mood / motivation and sleep quality.
class ScoreSelector extends StatelessWidget {
  const ScoreSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.tint = AppColors.brand,
    this.max = 5,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final Color tint;
  final int max;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        for (int i = 1; i <= max; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == max ? 0 : 8),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i <= value
                        ? tint.withOpacity(0.16)
                        : (isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: i == value ? tint : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '$i',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: i <= value
                          ? tint
                          : Theme.of(context).textTheme.bodySmall!.color,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
