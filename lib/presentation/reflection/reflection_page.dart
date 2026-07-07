import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../models/reflection.dart';
import '../../providers/app_providers.dart';
import '../../providers/log_store.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/chip_selector.dart';
import '../../widgets/coach_bubble.dart';
import '../../widgets/primary_button.dart';

class ReflectionPage extends ConsumerStatefulWidget {
  const ReflectionPage({super.key});

  @override
  ConsumerState<ReflectionPage> createState() => _ReflectionPageState();
}

class _ReflectionPageState extends ConsumerState<ReflectionPage> {
  int _energy = 3;
  int _mood = 3;
  int _motivation = 3;
  final _challenge = TextEditingController();
  String? _response;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(todayLogProvider).reflection;
    if (existing != null) {
      _energy = existing.energy;
      _mood = existing.mood;
      _motivation = existing.motivation;
      _challenge.text = existing.challenge;
    }
  }

  @override
  void dispose() {
    _challenge.dispose();
    super.dispose();
  }

  void _save() {
    final day = ref.read(currentDayProvider);
    final r = Reflection(
      energy: _energy,
      mood: _mood,
      motivation: _motivation,
      challenge: _challenge.text.trim(),
    );
    ref.read(logStoreProvider.notifier).setReflection(day, r);
    setState(() => _response = ref.read(coachServiceProvider).reflectionResponse(r));
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Evening reflection')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text('How do you feel today?', style: t.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('A quiet check-in before you sleep.', style: t.textTheme.bodyMedium),
          const SizedBox(height: 24),
          _ScaleCard(
            label: 'Energy',
            icon: Icons.bolt_rounded,
            tint: AppColors.accent,
            value: _energy,
            onChanged: (v) => setState(() => _energy = v),
          ),
          _ScaleCard(
            label: 'Mood',
            icon: Icons.sentiment_satisfied_rounded,
            tint: AppColors.info,
            value: _mood,
            onChanged: (v) => setState(() => _mood = v),
          ),
          _ScaleCard(
            label: 'Motivation',
            icon: Icons.local_fire_department_rounded,
            tint: AppColors.brand,
            value: _motivation,
            onChanged: (v) => setState(() => _motivation = v),
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Anything challenging today?', style: t.textTheme.titleMedium),
                const SizedBox(height: 12),
                TextField(
                  controller: _challenge,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    hintText: 'Write freely — no one else sees this.',
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Save reflection',
            icon: Icons.nightlight_round,
            gradient: AppColors.duskGradient,
            onPressed: _save,
          ),
          if (_response != null) ...[
            const SizedBox(height: 20),
            CoachBubble(message: _response!, gradient: AppColors.duskGradient),
          ],
        ],
      ),
    );
  }
}

class _ScaleCard extends StatelessWidget {
  const _ScaleCard({
    required this.label,
    required this.icon,
    required this.tint,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final Color tint;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: tint, size: 20),
                const SizedBox(width: 8),
                Text(label, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 14),
            ScoreSelector(value: value, onChanged: onChanged, tint: tint),
          ],
        ),
      ),
    );
  }
}
