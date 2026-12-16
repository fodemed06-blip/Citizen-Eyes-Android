import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '/backend/push_notifications/notification_service.dart';

/// Un rappel à programmer : quand, et quoi afficher.
class ReminderSpec {
  const ReminderSpec(this.when, this.title, this.body);
  final DateTime when;
  final String title;
  final String body;
}

/// Rappels locaux de « Mon espace » (rendez-vous et papiers).
///
/// Tout est recalculé à chaque synchronisation : les anciens rappels de la
/// plage [_firstId]…[_lastId] sont annulés puis reprogrammés. Rien ne passe
/// par le serveur. Sur le web, il n'y a pas de notification programmée.
class ReminderService {
  static const _firstId = 800000;
  static const _lastId = 800999;

  /// iOS limite à 64 notifications en attente : on garde les plus proches.
  static const _max = 48;

  static const _channelId = 'myspace_reminders';
  static const _channelName = 'Rappels Mon espace';

  static bool _tzReady = false;
  static String? _lastSignature;

  static bool get supported => !kIsWeb;

  static void _initTz() {
    if (_tzReady) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Paris'));
    _tzReady = true;
  }

  /// Demande l'autorisation d'afficher des notifications (Android 13+, iOS).
  static Future<void> requestPermission() async {
    if (!supported) return;
    final plugin = NotificationService.plugin;
    await plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Remplace tous les rappels de Mon espace par [specs].
  static Future<void> sync(List<ReminderSpec> specs) async {
    if (!supported) return;
    final now = DateTime.now();
    final upcoming = specs.where((s) => s.when.isAfter(now)).toList()
      ..sort((a, b) => a.when.compareTo(b.when));
    final kept = upcoming.take(_max).toList();

    // Rien n'a changé depuis la dernière fois : on ne touche à rien.
    final signature = kept
        .map((s) => '${s.when.millisecondsSinceEpoch}|${s.title}|${s.body}')
        .join('\n');
    if (signature == _lastSignature) return;

    try {
      _initTz();
      final plugin = NotificationService.plugin;
      final pending = await plugin.pendingNotificationRequests();
      for (final p in pending) {
        if (p.id >= _firstId && p.id <= _lastId) await plugin.cancel(p.id);
      }
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_launcher_foreground',
        ),
        iOS: DarwinNotificationDetails(),
      );
      var id = _firstId;
      for (final s in kept) {
        await plugin.zonedSchedule(
          id++,
          s.title,
          s.body,
          tz.TZDateTime.from(s.when, tz.local),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
      _lastSignature = signature;
    } catch (e) {
      debugPrint('ReminderService.sync: $e');
    }
  }
}
