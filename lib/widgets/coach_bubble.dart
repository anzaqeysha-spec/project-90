import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// The coach's voice — a soft gradient card with an avatar dot. Used across
/// screens to surface a single, concise line.
class CoachBubble extends StatelessWidget {
  const CoachBubble({
    super.key,
    required this.message,
    this.title = 'Coach',
    this.gradient = AppColors.brandGradient,
    this.compact = false,
  });

  final String message;
  final String title;
  final List<Color> gradient;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final isDark = t.brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gradient.last.withOpacity(0.28), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: gradient.last.withOpacity(0.4), blurRadius: 12),
              ],
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: t.textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: gradient.last,
                        letterSpacing: 0.3)),
                const SizedBox(height: 4),
                Text(message,
                    style: t.textTheme.bodyLarge!
                        .copyWith(height: 1.35, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
