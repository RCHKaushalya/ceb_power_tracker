import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/schedule_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  //Initializes the notifications
  static Future<void> initialize() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Colombo'));

    const AndroidInitializationSettings androidSetting =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings Settings = InitializationSettings(
      android: androidSetting,
    );

    await _plugin.initialize(Settings);
  }

  // Schedule a notification 15 minutes before the scheduled time
  static Future<void> scheduleNotification(PowerCut cut) async {
    final notifyAt = cut.startTime.subtract(const Duration(minutes: 15));

    if (notifyAt.isBefore(DateTime.now())) return;

    final tzNotifyAt = tz.TZDateTime.from(notifyAt, tz.local);

    await _plugin.zonedSchedule(
      cut.startTime.microsecondsSinceEpoch ~/ 1000,
      '⚡ Power Cut in 15 Minutes',
      '${cut.area} will lose power at ${_formatTime(cut.startTime)} for ${cut.durationMinutes} minutes.',
      tzNotifyAt,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'power_cut_channel', // Channel ID
          'Power Cut Alerts', // Channel name (shown in Android settings)
          channelDescription: 'Alerts before scheduled power cuts',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// cancels all schedule notifications
  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  /// Schedule notifications for all upcoming cuts
  static Future<void> scheduleAllNotifications(List<PowerCut> cuts) async {
    await cancelAll(); // Clear old ones first
    for (final cut in cuts.where((c) => c.isUpcoming)) {
      await scheduleNotification(cut);
    }
  }

  static String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
