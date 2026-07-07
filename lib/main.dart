import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'data/notification_service.dart';
import 'data/program_loader.dart';
import 'data/settings_repository.dart';
import 'providers/repository_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Offline-first store.
  await Hive.initFlutter();
  await Hive.openBox(AppConstants.boxLogs);
  await Hive.openBox(AppConstants.boxSettings);

  // Load the immutable 90-day plan once, up front.
  final program = await ProgramLoader().load();

  // Best-effort notification setup (safe to fail on unsupported platforms).
  await NotificationService.instance.init();
  final settings = SettingsRepository();
  await NotificationService.instance.requestPermissions();
  await NotificationService.instance.schedule(
    enabled: settings.notificationsEnabled,
    morningMinutes: settings.reminderMinutes(
        AppConstants.kMorningReminder, AppConstants.defaultMorningReminder),
    workoutMinutes: settings.reminderMinutes(
        AppConstants.kWorkoutReminder, AppConstants.defaultWorkoutReminder),
    nightMinutes: settings.reminderMinutes(
        AppConstants.kNightReminder, AppConstants.defaultNightReminder),
  );

  runApp(
    ProviderScope(
      overrides: [
        programProvider.overrideWithValue(program),
      ],
      child: const Project90App(),
    ),
  );
}
