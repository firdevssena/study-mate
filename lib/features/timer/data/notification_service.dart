import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

abstract interface class SessionNotifier {
  Future<void> init();
  Future<void> requestPermission();
  Future<void> scheduleSessionEnd({
    required DateTime at,
    required String title,
    required String body,
  });
  Future<void> cancelSessionEnd();
}

class LocalSessionNotifier implements SessionNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _id = 1;
  var _ready = false;

  @override
  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<void> requestPermission() async {
    await init();
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> scheduleSessionEnd({
    required DateTime at,
    required String title,
    required String body,
  }) async {
    await init();
    await cancelSessionEnd();
    // An absolute instant in UTC: correct regardless of device time zone.
    await _plugin.zonedSchedule(
      id: _id,
      scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'session_end',
          'Session end',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      ),
      // Exact alarms need a restricted permission on Android 14+. A few
      // seconds of delay is fine; the in-app timer is always exact.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancelSessionEnd() async {
    await init();
    await _plugin.cancel(id: _id);
  }
}

final sessionNotifierProvider =
    Provider<SessionNotifier>((ref) => LocalSessionNotifier());
