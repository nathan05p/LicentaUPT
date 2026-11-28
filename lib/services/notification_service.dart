import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _enabled = true;

  Future<void> init() async {
    if (_initialized) return;
    if (kIsWeb) {
      _enabled = false;
      _initialized = true;
      return;
    }

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(android: androidSettings, iOS: darwinSettings);
    await _plugin.initialize(initSettings);
    _initialized = true;

    await _rescheduleAll();
  }

  Future<void> setEnabled(bool enabled) async {
    if (kIsWeb) return;
    _enabled = enabled;
    if (!enabled) {
      await _plugin.cancelAll();
    } else {
      await requestPermissions();
      await _rescheduleAll();
    }
  }

  bool get isEnabled => _enabled;

  Future<void> requestPermissions() async {
    if (kIsWeb) return;
    if (Platform.isIOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } else if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  Future<void> _rescheduleAll() async {
    if (kIsWeb || !_enabled) return;
    await _plugin.cancelAll();

    // The Dawn Breaks (Daily 9 AM)
    await _scheduleDaily(
      id: 1,
      hour: 9,
      minute: 0,
      title: 'Dawn Breaks',
      body: 'Your kingdom awaits. Complete your quests.',
    );

    // Evening reflection / Mood Check-in (Daily 8 PM)
    await _scheduleDaily(
      id: 2,
      hour: 20,
      minute: 0,
      title: 'The Day Fades',
      body: 'How fares your spirit today?',
    );

    // Streak at risk (Daily 9 PM)
    await _scheduleDaily(
      id: 3,
      hour: 21,
      minute: 0,
      title: 'Streak at Peril!',
      body: 'Your streak is in peril, brave soul! Complete your rituals before midnight.',
    );

    // Weekly chronicle prompt (Sunday 6 PM)
    await _scheduleWeekly(
      id: 4,
      day: DateTime.sunday,
      hour: 18,
      minute: 0,
      title: 'A New Week Begins',
      body: '📖 Chronicle your past triumphs in the archives.',
    );
  }

  NotificationDetails get _platformDetails => const NotificationDetails(
    android: AndroidNotificationDetails(
      'medieval_life_channel',
      'Medieval Life OS Notifications',
      channelDescription: 'Daily quest and habit reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> _scheduleDaily({required int id, required int hour, required int minute, required String title, required String body}) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id, title, body, scheduledDate, _platformDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleWeekly({required int id, required int day, required int hour, required int minute, required String title, required String body}) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (scheduledDate.weekday != day) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 7));
    }

    await _plugin.zonedSchedule(
      id, title, body, scheduledDate, _platformDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  // ─── Dynamic / Ad-Hoc Notifications ─────────────────────────────

  Future<void> scheduleQuestReminder(String questId, String questName, DateTime reminderTime) async {
    if (!_enabled) return;
    final id = questId.hashCode.abs();
    final scheduledDate = tz.TZDateTime.from(reminderTime, tz.local);
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id,
      'Quest Approaches',
      '⚔️ Your quest "$questName" awaits completion!',
      scheduledDate,
      _platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleQuestOverdue(String questId, String questName, DateTime dueTime) async {
    if (!_enabled) return;
    // Prefix ID to avoid collision with reminder
    final id = ('overdue_$questId').hashCode.abs();
    final scheduledDate = tz.TZDateTime.from(dueTime, tz.local);
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id,
      'Quest Overdue!',
      '📜 The quest "$questName" has gone unfulfilled, my liege.',
      scheduledDate,
      _platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleHabitReminder(String habitId, String habitName, TimeOfDay timeOfDay) async {
    if (!_enabled) return;
    final id = ('habit_${habitId}_${timeOfDay.hour}_${timeOfDay.minute}').hashCode.abs();
    await _scheduleDaily(
      id: id,
      hour: timeOfDay.hour,
      minute: timeOfDay.minute,
      title: 'Ritual Time',
      body: '🌿 Time for your daily ritual: $habitName',
    );
  }

  Future<void> scheduleWaterReminder(int hour, bool isUnderHalf) async {
    if (!_enabled || !isUnderHalf) return;
    // Schedule one-off for water at specific hour
    final now = tz.TZDateTime.now(tz.local);
    var target = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, 0);
    if (target.isBefore(now)) return; // Only schedule future hours

    await _plugin.zonedSchedule(
      ('water_$hour').hashCode.abs(),
      'Hydration Needed',
      '💧 Your body thirsts, brave soul. Drink up.',
      target,
      _platformDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> showImmediateLevelUp(String titleName) async {
    if (!_enabled) return;
    await _plugin.show(
      99999,
      'LEVEL UP!',
      '⚔️ You are now $titleName!',
      _platformDetails,
    );
  }

  Future<void> showHabitMilestone(String habitName, int days) async {
    if (!_enabled) return;
    await _plugin.show(
      88888,
      'Milestone Reached!',
      '🔥 $days days of $habitName! Your legend grows stronger.',
      _platformDetails,
    );
  }

  Future<void> updateSchedule() async => _rescheduleAll();
}
