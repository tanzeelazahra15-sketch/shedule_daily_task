import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _timezoneInitialized = false;
  bool _channelCreated = false;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Initialize timezone FIRST - wrap in try-catch
      if (!_timezoneInitialized) {
        try {
          tz.initializeTimeZones();
          _timezoneInitialized = true;
        } catch (e) {
          print('⚠️ Timezone initialization error: $e');
          // Continue anyway - might work without timezone
        }
      }

      // Request permissions - don't fail if this fails
      try {
        await _requestPermissions();
      } catch (e) {
        print('⚠️ Permission request failed: $e');
        // Continue anyway
      }

      // Create notification channel FIRST (critical for Android)
      try {
        await _createNotificationChannel();
      } catch (e) {
        print('⚠️ Channel creation failed: $e');
        // Continue anyway - might still work
      }

      // Android initialization settings
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization settings
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      final initialized = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      if (initialized ?? true) {
        _initialized = true;
      }
    } catch (e, stackTrace) {
      print('❌ Error initializing notifications: $e');
      // Don't set _initialized = false here - allow retry
    }
  }

  Future<void> _createNotificationChannel() async {
    if (_channelCreated) return;

    try {
      const androidChannel = AndroidNotificationChannel(
        'task_reminders',
        'Task Reminders',
        description: 'Notifications for task reminders',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      );

      final androidImplementation = _notifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        await androidImplementation.createNotificationChannel(androidChannel);
        _channelCreated = true;
      }
    } catch (e) {
      print('❌ Error creating notification channel: $e');
      // Don't throw - allow retry
    }
  }

  Future<void> _requestPermissions() async {
    try {
      // Request notification permission (Android 13+)
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }

      // Request exact alarm permission (Android 12+)
      if (await Permission.scheduleExactAlarm.isDenied) {
        await Permission.scheduleExactAlarm.request();
      }
    } catch (e) {
      // Silently handle - permissions might not be available on all platforms
      print('⚠️ Permission request error: $e');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap safely
    try {
      print('Notification tapped: ${response.payload}');
    } catch (e) {
      // Don't crash on tap
    }
  }

  Future<void> scheduleTaskReminder({
    required int id,
    required String title,
    required String description,
    required DateTime scheduledDate,
  }) async {
    try {
      // Ensure initialized and channel created
      await initialize();
      await _createNotificationChannel();

      if (!_initialized) {
        return; // Silently return
      }

      // Ensure timezone is initialized
      if (!_timezoneInitialized) {
        try {
          tz.initializeTimeZones();
          _timezoneInitialized = true;
        } catch (e) {
          print('⚠️ Timezone initialization error: $e');
          return;
        }
      }

      // Cancel any existing notification
      try {
        await cancelNotification(id);
      } catch (e) {
        // Continue even if cancel fails
      }

      // Validate scheduled date
      final now = DateTime.now();
      if (scheduledDate.isBefore(now)) {
        return;
      }

      // Convert DateTime to TZDateTime safely
      tz.TZDateTime scheduledTZ;
      try {
        scheduledTZ = tz.TZDateTime.from(scheduledDate, tz.local);
      } catch (e) {
        try {
          scheduledTZ = tz.TZDateTime(
            tz.local,
            scheduledDate.year,
            scheduledDate.month,
            scheduledDate.day,
            scheduledDate.hour,
            scheduledDate.minute,
            scheduledDate.second,
          );
        } catch (e2) {
          print('❌ Failed to create TZDateTime: $e2');
          return;
        }
      }

      // Schedule the notification
      await _notifications.zonedSchedule(
        id,
        title,
        description,
        scheduledTZ,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_reminders',
            'Task Reminders',
            channelDescription: 'Notifications for task reminders',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            enableVibration: true,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
        payload: id.toString(),
      );
    } catch (e, stackTrace) {
      // CRITICAL: Never throw in release - just log
      print('❌ Error scheduling notification: $e');
      // Don't rethrow - prevents crashes
    }
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
    } catch (e) {
      // Silently handle cancellation errors
    }
  }

  Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
    } catch (e) {
      // Silently handle
    }
  }
}