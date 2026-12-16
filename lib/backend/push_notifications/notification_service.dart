import 'dart:typed_data';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

const _channelId = 'high_importance_channel_v2';
const _channelName = 'Notifications importantes';
const _notificationSound = RawResourceAndroidNotificationSound('positive_notification');

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Accès au plugin pour les rappels programmés (Mon espace).
  static FlutterLocalNotificationsPlugin get plugin => _plugin;

  static Future<void> initialize() async {
    if (kIsWeb) return;

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      importance: Importance.high,
      sound: _notificationSound,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_launcher_foreground'),
        iOS: DarwinInitializationSettings(),
      ),
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final notification = message.notification;
      if (notification == null) return;

      final imageUrl = notification.android?.imageUrl ??
          notification.apple?.imageUrl ??
          message.data['notification_image_url'] as String?;

      AndroidNotificationDetails androidDetails;

      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final response = await http.get(Uri.parse(imageUrl));
          final Uint8List bytes = response.bodyBytes;

          final bigPictureStyle = BigPictureStyleInformation(
            ByteArrayAndroidBitmap(bytes),
            largeIcon: const DrawableResourceAndroidBitmap('@mipmap/launcher_icon'),
            hideExpandedLargeIcon: false,
          );

          androidDetails = AndroidNotificationDetails(
            _channelId,
            _channelName,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@drawable/ic_launcher_foreground',
            largeIcon: const DrawableResourceAndroidBitmap('@mipmap/launcher_icon'),
            styleInformation: bigPictureStyle,
            sound: _notificationSound,
          );
        } catch (_) {
          androidDetails = _defaultAndroidDetails();
        }
      } else {
        androidDetails = _defaultAndroidDetails();
      }

      _plugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: androidDetails,
          iOS: const DarwinNotificationDetails(
            sound: 'positive_notification.wav',
            presentSound: true,
          ),
        ),
      );
    });
  }

  static AndroidNotificationDetails _defaultAndroidDetails() =>
      const AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@drawable/ic_launcher_foreground',
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/launcher_icon'),
        sound: _notificationSound,
      );
}
