import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Un recordatorio para programar en el teléfono.
class Reminder {
  final int id;
  final String body;
  final DateTime when; // hora local de Lima
  const Reminder({required this.id, required this.body, required this.when});
}

/// Recordatorios locales de Luna ("¿Cómo te fue en el examen?").
/// Se programan en el propio teléfono, así funcionan aunque el servidor no
/// tenga credenciales de notificaciones push.
class ReminderService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Qué hacer al tocar una notificación (recibe su payload, p. ej. "plan:12").
  void Function(String payload)? onTap;
  static const _base = 7000; // rango de ids reservado para seguimientos

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Lima'));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      ),
      onDidReceiveNotificationResponse: (r) {
        final payload = r.payload;
        if (payload != null && payload.isNotEmpty) onTap?.call(payload);
      },
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  /// Reemplaza los recordatorios programados por [reminders].
  Future<int> replaceAll(List<Reminder> reminders) async {
    await _init();
    for (var i = 0; i < 30; i++) {
      await _plugin.cancel(id: _base + i);
    }
    var scheduled = 0;
    final now = DateTime.now();
    for (final r in reminders.take(30)) {
      if (!r.when.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: _base + scheduled,
        title: 'Luna',
        body: r.body,
        scheduledDate: tz.TZDateTime.from(r.when, tz.local),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'luna_followups',
            'Mensajes de Luna',
            channelDescription: 'Luna te pregunta por lo que le contaste',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
      scheduled++;
    }
    return scheduled;
  }

  /// Muestra ya un aviso de plan nuevo ("Nuevo plan de cine: …").
  Future<void> showNewPlan(
      {required int planId,
      required String title,
      required String body}) async {
    await _init();
    await _plugin.show(
      id: 9000 + (planId % 1000),
      title: title,
      body: body,
      payload: 'plan:$planId',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'luna_plans',
          'Planes para ti',
          channelDescription: 'Planes nuevos con gente que comparte tus gustos',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
