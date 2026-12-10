import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Handles local daily Quiet Time & Scripture reminder notifications.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (_) {
      // Ignore initialization errors on unsupported/test platforms
    }
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required bool isTamil,
  }) async {
    await init();
    try {
      await _plugin.cancelAll();
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      const androidDetails = AndroidNotificationDetails(
        'daily_quiet_time',
        'Daily Quiet Time',
        channelDescription: 'Daily reminder for Quiet Time and Bible reading',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );

      await _plugin.zonedSchedule(
        id: 1,
        title: isTamil ? 'வார்த்தை • அமைதி நேரம்' : 'The Word • Quiet Time',
        body: isTamil
            ? 'இன்றைய வேத வாசிப்பு மற்றும் அமைதி நேரத்திற்கான நேரம்.'
            : 'Take a peaceful moment for your daily Scripture & Quiet Time.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Ignore scheduling errors on unsupported/test platforms
    }
  }

  Future<void> cancelReminders() async {
    await init();
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
