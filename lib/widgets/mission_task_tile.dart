import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';

/// A single checklist row with a satisfying check animation: the circle fills,
/// a check draws in, and the whole row gives a soft haptic tap.
class MissionTaskTile extends StatelessWidget {
  const MissionTaskTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.onToggle,
    this.trailing,
    this.onTapBody,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool done;
  final ValueChanged<bool> onToggle;
  final Widget? trailing;
  final VoidCallback? onTapBody;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final isDark = t.brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: done
            ? AppColors.brand.withOpacity(isDark ? 0.14 : 0.09)
            : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: done
              ? AppColors.brand.withOpacity(0.4)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTapBody ??
              () {
                HapticFeedback.selectionClick();
                onToggle(!done);
              },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                _CheckBubble(done: done, onTap: () {
                  HapticFeedback.mediumImpact();
                  onToggle(!done);
                }),
                const SizedBox(width: 14),
                Icon(icon,
                    size: 20,
                    color: done ? AppColors.brand : t.textTheme.bodySmall!.color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: t.textTheme.titleMedium!.copyWith(
                          decoration: done ? TextDecoration.lineThrough : null,
                          color: done
                              ? t.textTheme.bodySmall!.color
                              : t.textTheme.titleMedium!.color,
                        ),
                        child: Text(title),
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle, style: t.textTheme.bodySmall),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckBubble extends StatelessWidget {
  const _CheckBubble({required this.done, required this.onTap});
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: done ? 1 : 0, end: done ? 1 : 0),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutBack,
        builder: (context, v, _) {
          return Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: done
                  ? const LinearGradient(colors: AppColors.brandGradient)
                  : null,
              color: done ? null : Colors.transparent,
              border: Border.all(
                color: done
                    ? Colors.transparent
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                width: 2,
              ),
            ),
            child: Center(
              child: CustomPaint(
                size: const Size(14, 14),
                painter: _CheckPainter(v),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final p1 = Offset(size.width * 0.18, size.height * 0.55);
    final p2 = Offset(size.width * 0.42, size.height * 0.78);
    final p3 = Offset(size.width * 0.84, size.height * 0.28);

    final path = Path()..moveTo(p1.dx, p1.dy);
    if (progress < 0.5) {
      final t = progress / 0.5;
      path.lineTo(p1.dx + (p2.dx - p1.dx) * t, p1.dy + (p2.dy - p1.dy) * t);
    } else {
      path.lineTo(p2.dx, p2.dy);
      final t = (progress - 0.5) / 0.5;
      path.lineTo(p2.dx + (p3.dx - p2.dx) * t, p2.dy + (p3.dy - p2.dy) * t);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}
