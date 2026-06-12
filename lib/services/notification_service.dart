import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import '../models/pet.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings);
    await _createChannels();
  }

  /// One channel per animal sound. Android plays the channel's sound
  /// even when the app is closed.
  Future<void> _createChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    // Build a channel for every distinct sound among pet types
    final created = <String>{};
    for (final type in PetType.values) {
      if (created.contains(type.channelId)) continue;
      created.add(type.channelId);

      final channel = AndroidNotificationChannel(
        type.channelId,
        type.channelName,
        description: 'Recordatorios con sonido de ${type.label.toLowerCase()}',
        importance: Importance.max,
        enableVibration: true,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(type.soundResource),
      );
      await android.createNotificationChannel(channel);
    }
  }

  Future<void> scheduleReminder({
    required int id,
    required String petName,
    required String reminderLabel,
    required String emoji,
    required PetType petType,
    required DateTime scheduledTime,
  }) async {
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);
    final formattedTime = DateFormat('HH:mm').format(tzTime);

    final androidDetails = AndroidNotificationDetails(
      petType.channelId,
      petType.channelName,
      channelDescription:
          'Recordatorios con sonido de ${petType.label.toLowerCase()}',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound(petType.soundResource),
      enableVibration: true,
      styleInformation: BigTextStyleInformation(
        '$petName te necesita ahora mismo 🐾',
        contentTitle: '$emoji ¡Hora de ${reminderLabel.toLowerCase()} para $petName!',
      ),
    );

    final details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        id,
        '$emoji ¡Hora de ${reminderLabel.toLowerCase()}!',
        '$petName te necesita — $formattedTime',
        tzTime,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: '$petName|$reminderLabel',
      );
    } catch (_) {
      // notification in the past or scheduling failed - skip silently
    }
  }

  Future<void> cancelReminder(int id) async {
    await _plugin.cancel(id);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
