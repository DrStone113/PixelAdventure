import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  // Khởi tạo notification service
  static Future<void> initialize() async {
    if (_initialized) return;

    // Khởi tạo timezone
    tz.initializeTimeZones();

    // Android settings - using app launcher icon for notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for Android 13+
    await _requestPermissions();

    _initialized = true;
  }

  // Request permissions
  static Future<void> _requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();
  }

  // Xử lý khi tap vào notification
  static void _onNotificationTapped(NotificationResponse response) {
    // ignore: avoid_print
    print('Notification tapped: ${response.payload}');
    // Có thể navigate đến màn hình cụ thể dựa vào payload
  }

  // Hiển thị notification ngay lập tức
  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'instant_channel',
      'Instant Notifications',
      channelDescription: 'Notifications shown immediately',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      icon: '@mipmap/ic_launcher',
      largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);
  }

  // Achievement unlocked notification
  static Future<void> showAchievementUnlocked(String achievementName) async {
    await showInstantNotification(
      id: 100,
      title: '🏆 Achievement Unlocked!',
      body: achievementName,
      payload: 'achievement',
    );
  }

  // Level completed notification
  static Future<void> showLevelCompleted(int level, int score) async {
    await showInstantNotification(
      id: 200,
      title: '✅ Level $level Completed!',
      body: 'Score: $score points',
      payload: 'level_complete',
    );
  }

  // High score notification
  static Future<void> showNewHighScore(int score) async {
    await showInstantNotification(
      id: 300,
      title: '🎉 New High Score!',
      body: 'You scored $score points!',
      payload: 'high_score',
    );
  }

  // Daily reminder notification (scheduled)
  static Future<void> scheduleDailyReminder() async {
    await _notifications.zonedSchedule(
      400,
      '🎮 Time to Play!',
      'Come back and beat your high score in Pixel Adventure!',
      _nextInstanceOfTime(20, 0), // 8:00 PM mỗi ngày
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Reminders',
          channelDescription: 'Daily game reminders',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Helper: Tính thời gian tiếp theo cho giờ cụ thể
  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  // Cancel notification
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Game reminder after inactivity
  static Future<void> scheduleInactivityReminder() async {
    final scheduledDate = tz.TZDateTime.now(tz.local).add(
      const Duration(hours: 24),
    );

    await _notifications.zonedSchedule(
      500,
      '👋 We miss you!',
      'Your adventure awaits! Come back and play.',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'inactivity_reminder',
          'Inactivity Reminders',
          channelDescription: 'Reminders when you haven\'t played',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
