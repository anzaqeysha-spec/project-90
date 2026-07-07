import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// At most three gentle daily reminders. Never spam.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const int _idMorning = 1001;
  static const int _idWorkout = 1002;
  static const int _idNight = 1003;

  Future<void> init() async {
    if (_ready) return;
    try {
      tz.initializeTimeZones();
      _configureLocalTimeZone();
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings();
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
      );
      _ready = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  /// The `timezone` package has no device-timezone lookup, and `tz.local`
  /// defaults to UTC. We pick a location whose *current* UTC offset matches the
  /// device, falling back to Asia/Jakarta (this program's home region).
  void _configureLocalTimeZone() {
    try {
      final offset = DateTime.now().timeZoneOffset;
      final now = DateTime.now().toUtc();
      for (final name in tz.timeZoneDatabase.locations.keys) {
        final loc = tz.getLocation(name);
        if (tz.TZDateTime.from(now, loc).timeZoneOffset == offset) {
          tz.setLocalLocation(loc);
          return;
        }
      }
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (e) {
      debugPrint('Local timezone config skipped: $e');
    }
  }

  Future<void> requestPermissions() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('Notification permission request skipped: $e');
    }
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// (Re)schedule the three daily reminders. Times are minutes-from-midnight.
  Future<void> schedule({
    required bool enabled,
    required int morningMinutes,
    required int workoutMinutes,
    required int nightMinutes,
  }) async {
    await init();
    await cancelAll();
    if (!enabled || !_ready) return;

    await _daily(_idMorning, morningMinutes, 'Good morning ☀️',
        "Today's mission is waiting.");
    await _daily(_idWorkout, workoutMinutes, 'Move a little 🏃',
        'One small workout is better than none.');
    await _daily(_idNight, nightMinutes, 'Before you sleep 🌙',
        "Finish today's checklist and reflect.");
  }

  Future<void> _daily(int id, int minutes, String title, String body) async {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    if (when.isBefore(now)) when = when.add(const Duration(days: 1));

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'project90_daily',
        'Daily reminders',
        channelDescription: 'Up to three gentle nudges a day',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time, // repeat daily
      );
    } catch (e) {
      debugPrint('Schedule failed for $id: $e');
    }
  }
}
