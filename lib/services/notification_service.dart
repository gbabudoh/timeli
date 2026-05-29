import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  /// Initialize the notification service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      tz_data.initializeTimeZones();

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      final granted = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      _isInitialized = granted ?? false;
      return _isInitialized;
    } catch (e) {
      debugPrint('Notification initialization error: $e');
      return false;
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to relevant screen
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// Request notification permissions
  Future<bool> requestPermissions() async {
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final iOS = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    if (android != null) {
      await android.requestNotificationsPermission();
    }
    if (iOS != null) {
      await iOS.requestPermissions(alert: true, badge: true, sound: true);
    }
    return true;
  }

  /// Show immediate notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'timeli_channel',
      'Timeli Notifications',
      channelDescription: 'Notifications for time zone alerts and reminders',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(id, title, body, details, payload: payload);
  }

  /// Schedule a notification for a specific time
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'timeli_scheduled',
      'Timeli Scheduled Notifications',
      channelDescription: 'Scheduled reminders and alerts',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Schedule meeting reminder
  Future<void> scheduleMeetingReminder({
    required String meetingId,
    required String title,
    required DateTime meetingTime,
    required List<String> participants,
    int minutesBefore = 15,
  }) async {
    final reminderTime = meetingTime.subtract(Duration(minutes: minutesBefore));
    final participantList = participants.take(3).join(', ');
    
    await scheduleNotification(
      id: meetingId.hashCode,
      title: '📅 Meeting in $minutesBefore minutes',
      body: '$title with $participantList',
      scheduledTime: reminderTime,
      payload: 'meeting:$meetingId',
    );
  }

  /// Schedule jet lag adjustment reminder
  Future<void> scheduleJetLagReminder({
    required String tripId,
    required String title,
    required String tip,
    required DateTime reminderTime,
  }) async {
    await scheduleNotification(
      id: '${tripId}_${reminderTime.millisecondsSinceEpoch}'.hashCode,
      title: '✈️ Jet Lag Tip: $title',
      body: tip,
      scheduledTime: reminderTime,
      payload: 'jetlag:$tripId',
    );
  }

  /// Schedule "best time to call" notification
  Future<void> scheduleBestTimeToCall({
    required String contactId,
    required String contactName,
    required String contactCity,
    required DateTime optimalTime,
  }) async {
    await scheduleNotification(
      id: '${contactId}_call'.hashCode,
      title: '📞 Good time to call $contactName',
      body: 'It\'s business hours in $contactCity now',
      scheduledTime: optimalTime,
      payload: 'contact:$contactId',
    );
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}
