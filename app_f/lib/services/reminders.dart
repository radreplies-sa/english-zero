import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class ReminderService {
  final FlutterLocalNotificationsPlugin _p = FlutterLocalNotificationsPlugin();
  bool _init = false;

  Future<void> init() async {
    if (_init) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Riyadh')); // safe default for this app's audience
      }
      await _p.initialize(
          settings: const InitializationSettings(
              android: AndroidInitializationSettings('@mipmap/ic_launcher')));
      _init = true;
    } catch (e) {
      debugPrint('reminders init failed: $e');
    }
  }

  Future<bool> requestPermission() async {
    await init();
    try {
      final a = _p.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await a?.requestNotificationsPermission() ?? true;
    } catch (_) {
      return false;
    }
  }

  tz.TZDateTime _next(int minuteOfDay, {bool skipToday = false}) {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, minuteOfDay ~/ 60, minuteOfDay % 60);
    if (skipToday || when.isBefore(now)) when = when.add(const Duration(days: 1));
    return when;
  }

  /// Daily reminder (id 1), repeats every day.
  Future<void> schedule(int hourIn, int minuteIn, {int goalMinutes = 20}) async {
    final hour = hourIn.clamp(0, 23);
    final minute = minuteIn.clamp(0, 59);
    await init();
    if (!_init) return;
    try {
      await _p.cancel(id: 1);
      await _p.zonedSchedule(
        id: 1,
        title: 'English من الصفر',
        body: 'حان وقت جلسة اليوم! هدفك $goalMinutes دقيقة 🔥',
        scheduledDate: _next(hour * 60 + minute),
        notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
                'daily', 'تذكير يومي',
                channelDescription: 'تذكير بدرس اليوم',
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority)),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }

  /// One-time evening nudge (id 2). The app re-arms it every time it opens: when today's
  /// goal is already done it is set for tomorrow, so it never fires after a finished day.
  Future<void> scheduleNudge(int minuteOfDayIn, {required bool skipToday, int goalMinutes = 20}) async {
    final minuteOfDay = minuteOfDayIn.clamp(0, 1439);
    await init();
    if (!_init) return;
    try {
      await _p.cancel(id: 2);
      await _p.zonedSchedule(
        id: 2,
        title: 'English من الصفر',
        body: 'ما أكملت هدف اليوم ($goalMinutes دقيقة). جلسة قصيرة تحافظ على سلسلتك.',
        scheduledDate: _next(minuteOfDay, skipToday: skipToday),
        notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
                'nudge', 'تنبيه الهدف',
                channelDescription: 'تنبيه مسائي إن لم يكتمل هدف اليوم',
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority)),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {}
  }

  Future<void> cancel() async {
    await init();
    try {
      await _p.cancel(id: 1);
      await _p.cancel(id: 2);
    } catch (_) {}
  }
}
