import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';
import 'dart:math';
import 'workout_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone with local timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata')); // Set to Indian timezone
    
    // Android initialization settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // iOS initialization settings - enable foreground notifications
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      // These settings allow notifications to show even when app is in foreground
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions
    await _requestPermissions();

    _initialized = true;
    print('NotificationService initialized successfully');
  }

  /// Request notification permissions
  Future<bool> _requestPermissions() async {
    // iOS permissions
    final iosPermission = await _notifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    // Android 13+ permissions
    final androidPermission = await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    print('iOS Permission: $iosPermission, Android Permission: $androidPermission');
    return iosPermission ?? androidPermission ?? false;
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // Handle navigation based on notification payload
    print('Notification tapped: ${response.payload}');
  }

  /// Send a test notification immediately (for debugging)
  Future<void> sendTestNotification() async {
    await _notifications.show(
      999,
      '🔔 Test Notification',
      'If you see this, notifications are working!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'test_channel',
          'Test Notifications',
          channelDescription: 'Test notification channel',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
    print('Test notification sent');
  }

  /// Schedule daily workout reminder
  Future<void> scheduleWorkoutReminder(TimeOfDay time) async {
    await _notifications.zonedSchedule(
      0, // Notification ID
      '💪 Time to Hit the Gym!',
      'Your body is ready for today\'s workout. Let\'s crush it!',
      _nextInstanceOfTime(time),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'workout_reminders',
          'Workout Reminders',
          channelDescription: 'Daily reminders for your workout sessions',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'workout',
    );
  }

  /// Schedule meal notifications
  Future<void> scheduleMealNotifications({
    required TimeOfDay breakfast,
    required TimeOfDay lunch,
    required TimeOfDay dinner,
  }) async {
    // Breakfast
    await _notifications.zonedSchedule(
      1,
      '🍳 Breakfast Time!',
      'Start your day right. Track your morning meal.',
      _nextInstanceOfTime(breakfast),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'meal_reminders',
          'Meal Reminders',
          channelDescription: 'Reminders to log your meals',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'meal_breakfast',
    );

    // Lunch
    await _notifications.zonedSchedule(
      2,
      '🥗 Lunch Time!',
      'Time to refuel. Don\'t forget to log your meal.',
      _nextInstanceOfTime(lunch),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'meal_reminders',
          'Meal Reminders',
          channelDescription: 'Reminders to log your meals',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'meal_lunch',
    );

    // Dinner
    await _notifications.zonedSchedule(
      3,
      '🍽️ Dinner Time!',
      'Last meal of the day. Track your nutrition.',
      _nextInstanceOfTime(dinner),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'meal_reminders',
          'Meal Reminders',
          channelDescription: 'Reminders to log your meals',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'meal_dinner',
    );
  }

  /// Schedule water intake reminders (every N hours)
  Future<void> scheduleWaterReminders(int intervalHours) async {
    // Cancel existing water reminders
    for (int i = 10; i < 20; i++) {
      await _notifications.cancel(i);
    }

    // Schedule reminders from 9 AM to 9 PM
    const startHour = 9;
    const endHour = 21;
    int notificationId = 10;

    for (int hour = startHour; hour < endHour; hour += intervalHours) {
      await _notifications.zonedSchedule(
        notificationId++,
        '💧 Stay Hydrated!',
        'Time to drink some water. Keep your body hydrated!',
        _nextInstanceOfTime(TimeOfDay(hour: hour, minute: 0)),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'water_reminders',
            'Water Reminders',
            channelDescription: 'Reminders to drink water',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'water',
      );
    }
  }

  /// Schedule rest day reminder
  Future<void> scheduleRestDayReminder() async {
    await _notifications.zonedSchedule(
      20,
      '😴 Rest Day Reminder',
      'Recovery is just as important as training. Take it easy today!',
      _nextInstanceOfTime(const TimeOfDay(hour: 10, minute: 0)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'rest_reminders',
          'Rest Day Reminders',
          channelDescription: 'Reminders for rest and recovery',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: 'rest',
    );
  }

  /// Schedule rest timer notification
  Future<void> scheduleRestTimerNotification(int durationSeconds) async {
    // Cancel any existing rest timer notification
    await cancelNotification(100);

    final scheduledDate = tz.TZDateTime.now(tz.local).add(Duration(seconds: durationSeconds));

    await _notifications.zonedSchedule(
      100, // Fixed ID for rest timer
      '⏰ Rest Finished!',
      'Time to get back to work! 💪',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'rest_timer',
          'Rest Timer',
          channelDescription: 'Notifications for rest timer completion',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: 'default',
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: 'rest_timer_complete',
    );
  }

  /// Schedule muscle recovery notification based on scientific recovery times
  Future<void> scheduleMuscleRecovery(List<String> muscles) async {
    if (muscles.isEmpty) return;

    // Group muscles by recovery time
    final Map<int, List<String>> musclesByTime = {};

    for (final muscle in muscles) {
      // Default to 48 hours if not found
      final hours = WorkoutService.recoveryTimes[muscle] ?? 48;
      if (!musclesByTime.containsKey(hours)) {
        musclesByTime[hours] = [];
      }
      musclesByTime[hours]!.add(muscle);
    }

    // Schedule notifications for each time group
    for (final entry in musclesByTime.entries) {
      final hours = entry.key;
      final muscleList = entry.value;
      final muscleStr = muscleList.join(', ');
      
      final scheduledDate = tz.TZDateTime.now(tz.local).add(Duration(hours: hours));
      
      // Create a unique ID based on the muscle string hash + hours
      final notificationId = 200 + (muscleStr.hashCode % 100) + hours;

      await _notifications.zonedSchedule(
        notificationId,
        '🔋 Muscles Recovered!',
        'Your $muscleStr should be fully recovered. Ready to train again?',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'recovery_reminders',
            'Recovery Updates',
            channelDescription: 'Notifications about muscle recovery status',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'recovery',
      );
      
      print('DEBUG: Scheduled recovery for $muscleStr in $hours hours');
    }
  }

  /// Schedule motivational quotes for the next few days
  Future<void> scheduleMotivationalQuotes() async {
    final quotes = [
      "Consistency is what transforms average into excellence.",
      "Your body can stand almost anything. It’s your mind that you have to convince.",
      "The only bad workout is the one that didn't happen.",
      "Don't stop when you're tired. Stop when you're done.",
      "Discipline is doing what needs to be done, even if you don't want to do it.",
      "Sweat is just fat crying.",
      "Motivation is what gets you started. Habit is what keeps you going.",
      "A one-hour workout is only 4% of your day. No excuses.",
      "Fitness is not about being better than someone else. It’s about being better than you were yesterday.",
      "Eat clean, train dirty.",
    ];

    final random = Random();
    final now = tz.TZDateTime.now(tz.local);

    // Schedule for the next 3 days
    for (int i = 1; i <= 3; i++) {
      // Morning motivation (8:00 AM)
      final morningDate = tz.TZDateTime(tz.local, now.year, now.month, now.day + i, 8, 0);
      final morningQuote = quotes[random.nextInt(quotes.length)];
      
      await _notifications.zonedSchedule(
        300 + i,
        '🔥 Morning Motivation',
        morningQuote,
        morningDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'motivation',
            'Motivation',
            channelDescription: 'Daily motivational quotes',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
            styleInformation: BigTextStyleInformation(''),
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'motivation',
      );

      // Evening check-in (6:00 PM)
      final eveningDate = tz.TZDateTime(tz.local, now.year, now.month, now.day + i, 18, 0);
      
      await _notifications.zonedSchedule(
        350 + i,
        '🥗 Fuel Your Body',
        'Did you eat clean today? Remember, abs are made in the kitchen!',
        eveningDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'motivation',
            'Motivation',
            channelDescription: 'Daily motivational quotes',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'motivation',
      );
    }
  }

  /// Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Helper to get next instance of a specific time
  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If the scheduled time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}
