import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:firebase_messaging/firebase_messaging.dart';


class NotificationModel {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones(); //initialize timezone data, hardcode to this timezone 
    tz.setLocalLocation(tz.getLocation('America/Chicago'));
    

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher'); // Use the app icon as the notification icon

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,   
    );

    await _notifications.initialize(settings); // Initialize the notifications plugin with the specified settings

    await _notifications   // Request the exact alarms permission 
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  

  static Future<void> scheduleNotification(DateTime tzBedTime) async {
    
    final tz.TZDateTime bedTime = _nextInstanceOfTime(tzBedTime.hour, tzBedTime.minute); //create a time instance for bedtime

      print('Input bedtime: $tzBedTime');  //deugging prints to verify correct timezone handling and scheduling of notifications
    print('TZ bedtime: $bedTime');
    print('Current time: ${tz.TZDateTime.now(tz.local)}');
    print('30 min warning time: ${bedTime.subtract(const Duration(minutes: 30))}');

    await _notifications.zonedSchedule(
      0,
      "30 Minutes Until Bedtime",   // Schedule a notification for 30 minutes before bedtime
      "Time to Wind Down",
      bedTime.subtract(const Duration(minutes: 30)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'sleep_reminder_channel',
          'Sleep Reminders',
          channelDescription: 'Channel for sleep reminder notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      //matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    await _notifications.zonedSchedule(
      1,  // Schedule a notification for bedtime
      "It's Bedtime!",
      "Time to Sleep",
      bedTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'sleep_reminder_channel',
          'Sleep Reminders',
          channelDescription: 'Channel for sleep reminder notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      //matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    // await _notifications.show( //hardcoded for testing purposes, will trigger after sleep record is added
    //   1,
    //   "It's Bedtime!",
    //   "Time to Sleep",
    //   const NotificationDetails(
    //     android: AndroidNotificationDetails(
    //       'sleep_reminder_channel',
    //       'Sleep Reminders',
    //       channelDescription: 'Channel for sleep reminder notifications',
    //       importance: Importance.max,
    //       priority: Priority.high,
    //     ),
    //   ),
    // );
  }


  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {  //helper function to convert DateTime to TZDateTime and ensure the notification is
                                                                    // scheduled for the next occurrence of the specified time
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  static Future<void> initializeFCM() async {
    final messaging = FirebaseMessaging.instance;
    
    await messaging.requestPermission();

    
    
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _notifications.show(
            0,
            message.notification?.title,
            message.notification?.body,
            const NotificationDetails(
                android: AndroidNotificationDetails(
                    'admin_channel',
                    'Admin Notifications',
                    importance: Importance.max,
                    priority: Priority.high,
                ),
            ),
        );
    });
  }
}

