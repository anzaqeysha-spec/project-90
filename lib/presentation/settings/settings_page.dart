import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/notification_service.dart';
import '../../providers/app_providers.dart';
import '../../providers/log_store.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/section_header.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _rescheduleNotifications(WidgetRef ref) async {
    final s = ref.read(settingsRepositoryProvider);
    await NotificationService.instance.schedule(
      enabled: s.notificationsEnabled,
      morningMinutes:
          s.reminderMinutes(AppConstants.kMorningReminder, AppConstants.defaultMorningReminder),
      workoutMinutes:
          s.reminderMinutes(AppConstants.kWorkoutReminder, AppConstants.defaultWorkoutReminder),
      nightMinutes:
          s.reminderMinutes(AppConstants.kNightReminder, AppConstants.defaultNightReminder),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(settingsVersionProvider); // rebuild on any settings write
    final themeMode = ref.watch(themeControllerProvider);
    final settings = ref.watch(settingsRepositoryProvider);
    final reminders = ref.watch(remindersProvider);
    final notifEnabled = settings.notificationsEnabled;
    final program = ref.watch(programProvider);
    final currentDay = ref.watch(currentDayProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const SectionHeader('Appearance'),
          AppCard(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                _ThemeOption(
                  label: 'System',
                  icon: Icons.brightness_auto_rounded,
                  selected: themeMode == ThemeMode.system,
                  onTap: () => ref.read(themeControllerProvider.notifier).set(ThemeMode.system),
                ),
                _ThemeOption(
                  label: 'Light',
                  icon: Icons.light_mode_rounded,
                  selected: themeMode == ThemeMode.light,
                  onTap: () => ref.read(themeControllerProvider.notifier).set(ThemeMode.light),
                ),
                _ThemeOption(
                  label: 'Dark',
                  icon: Icons.dark_mode_rounded,
                  selected: themeMode == ThemeMode.dark,
                  onTap: () => ref.read(themeControllerProvider.notifier).set(ThemeMode.dark),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          SectionHeader('Reminders', subtitle: 'Never more than three a day'),
          AppCard(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.brand,
                  title: const Text('Daily reminders'),
                  value: notifEnabled,
                  onChanged: (v) async {
                    await settings.setNotificationsEnabled(v);
                    if (v) await NotificationService.instance.requestPermissions();
                    await _rescheduleNotifications(ref);
                    ref.read(settingsVersionProvider.notifier).state++;
                  },
                ),
                const Divider(),
                _TimeRow(
                  label: 'Morning',
                  subtitle: "Today's mission is waiting",
                  minutes: reminders[AppConstants.kMorningReminder]!,
                  enabled: notifEnabled,
                  onPick: (m) async {
                    await settings.setReminderMinutes(AppConstants.kMorningReminder, m);
                    await _rescheduleNotifications(ref);
                    ref.read(settingsVersionProvider.notifier).state++;
                  },
                ),
                _TimeRow(
                  label: 'Workout',
                  subtitle: 'One small workout is better than none',
                  minutes: reminders[AppConstants.kWorkoutReminder]!,
                  enabled: notifEnabled,
                  onPick: (m) async {
                    await settings.setReminderMinutes(AppConstants.kWorkoutReminder, m);
                    await _rescheduleNotifications(ref);
                    ref.read(settingsVersionProvider.notifier).state++;
                  },
                ),
                _TimeRow(
                  label: 'Reflection',
                  subtitle: 'Finish the checklist before sleeping',
                  minutes: reminders[AppConstants.kNightReminder]!,
                  enabled: notifEnabled,
                  onPick: (m) async {
                    await settings.setReminderMinutes(AppConstants.kNightReminder, m);
                    await _rescheduleNotifications(ref);
                    ref.read(settingsVersionProvider.notifier).state++;
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const SectionHeader('Data'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.ios_share_rounded),
                  title: const Text('Export data'),
                  subtitle: const Text('Share your logs as JSON'),
                  onTap: () {
                    final json = ref.read(logRepositoryProvider).exportJson();
                    Share.share(json, subject: 'Project 90 — my data');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded, color: AppColors.danger),
                  title: const Text('Reset program',
                      style: TextStyle(color: AppColors.danger)),
                  subtitle: const Text('Erase all logs and start over'),
                  onTap: () => _confirmReset(context, ref),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          SectionHeader('Program', subtitle: 'Started ${_dateLabel(program.startDate)}'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Viewing day', style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    Text('Day $currentDay / ${program.durationDays}',
                        style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            color: AppColors.brand)),
                  ],
                ),
                Slider(
                  value: currentDay.toDouble(),
                  min: 1,
                  max: program.durationDays.toDouble(),
                  divisions: program.durationDays - 1,
                  activeColor: AppColors.brand,
                  onChanged: (v) => ref
                      .read(settingsRepositoryProvider)
                      .setOverrideDay(v.round())
                      .then((_) => ref.read(settingsVersionProvider.notifier).state++),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => ref
                        .read(settingsRepositoryProvider)
                        .setOverrideDay(null)
                        .then((_) => ref.read(settingsVersionProvider.notifier).state++),
                    child: const Text('Sync to real date'),
                  ),
                ),
                Text('For reviewing or testing other days. Real day is based on the start date.',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('${AppConstants.appName} · ${AppConstants.tagline}',
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }

  String _dateLabel(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset program?'),
        content: const Text(
            'This permanently erases every logged day, weight, run and reflection. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(logStoreProvider.notifier).resetProgram();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Program reset. A fresh 90 days awaits.')),
        );
      }
    }
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.brand.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? AppColors.brand : null, size: 22),
              const SizedBox(width: 14),
              Text(label,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: selected ? AppColors.brand : null)),
              const Spacer(),
              if (selected) const Icon(Icons.check_rounded, color: AppColors.brand),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.subtitle,
    required this.minutes,
    required this.enabled,
    required this.onPick,
  });
  final String label;
  final String subtitle;
  final int minutes;
  final bool enabled;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.brand.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(Fmt.minutesToClock(minutes),
              style: const TextStyle(color: AppColors.brandDeep, fontWeight: FontWeight.w700)),
        ),
        onTap: enabled
            ? () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
                );
                if (picked != null) onPick(picked.hour * 60 + picked.minute);
              }
            : null,
      ),
    );
  }
}
