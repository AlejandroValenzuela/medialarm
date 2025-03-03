import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final Logger _logger = Logger('NotificationService');

  NotificationService._internal();

  Future<void> initNotifications() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        if (response.payload != null) {
          _logger.info(
              "Acción recibida: ${response.actionId}, payload: ${response.payload}");
          // Se registra la acción sin cancelar ni reprogramar la notificación.
        }
      },
    );

    await _createNotificationChannel();
  }

  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'medialarm_channel',
      'MediAlarm Notifications',
      description: 'Notificaciones de recordatorio de medicamentos.',
      importance: Importance.max,
      enableVibration: true,
      playSound: true,
    );

    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(channel);
    }
  }

  Future<void> showNotification(
      int id,
      String medicineName,
      DateTime scheduledTime) async {
    tz.TZDateTime tzScheduleTime =
        tz.TZDateTime.from(scheduledTime, tz.local);

    // Definir acciones para la notificación.
    const AndroidNotificationAction takeAction = AndroidNotificationAction(
      'TAKE_MEDICINE',
      'Tomar',
      showsUserInterface: true,
    );
    const AndroidNotificationAction cancelAction = AndroidNotificationAction(
      'CANCEL_REMINDER',
      'Cancelar',
      showsUserInterface: true,
    );

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'medialarm_channel',
      'MediAlarm Notifications',
      channelDescription: 'Notificaciones de recordatorio de medicamentos.',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      actions: <AndroidNotificationAction>[takeAction, cancelAction],
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    final String formattedTime =
        DateFormat('hh:mm a').format(tzScheduleTime);

    try {
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id + tzScheduleTime.millisecondsSinceEpoch.remainder(1000000),
        "Es hora de tu $medicineName",
        "Tómalo a las $formattedTime",
        tzScheduleTime,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: medicineName,
      );
    } catch (e, st) {
      _logger.severe(
          "Error al programar la notificación: $e", e, st);
    }
  }

  Future<void> scheduleNotifications(
      int id,
      String medicineName,
      List<DateTime> scheduledTimes) async {
    for (DateTime scheduledTime in scheduledTimes) {
      await showNotification(id, medicineName, scheduledTime);
      id++;
    }
  }

  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }
}