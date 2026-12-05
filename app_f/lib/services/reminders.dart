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
    } catch (_) {}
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

  Future<void> schedule(int hourIn, int minuteIn) async {
    final hour = hourIn.clamp(0, 23);
    final minute = minuteIn.clamp(0, 59);
    await init();
    if (!_init) return;
    try {
      await _p.cancelAll();
      final now = tz.TZDateTime.now(tz.local);
      var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (when.isBefore(now)) when = when.add(const Duration(days: 1));
      await _p.zonedSchedule(
        id: 1,
        title: 'English من الصفر',
        body: 'حان وقت درس اليوم! 10 دقائق تكفي للحفاظ على سلسلتك 🔥',
        scheduledDate: when,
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

  Future<void> cancel() async {
    await init();
    try {
      await _p.cancelAll();
    } catch (_) {}
  }
}
