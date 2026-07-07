import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// The single rounded-card primitive used everywhere. Soft border in light
/// mode, subtle elevation-free fill in dark mode.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.gradient,
    this.color,
    this.borderRadius = 24,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    final decoration = BoxDecoration(
      color: gradient == null
          ? (color ?? (isDark ? AppColors.darkSurface : AppColors.lightSurface))
          : null,
      gradient: gradient,
      borderRadius: radius,
      border: gradient == null
          ? Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 1,
            )
          : null,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
    );

    final content = Padding(padding: padding, child: child);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(decoration: decoration, child: content),
      ),
    );
  }
}
