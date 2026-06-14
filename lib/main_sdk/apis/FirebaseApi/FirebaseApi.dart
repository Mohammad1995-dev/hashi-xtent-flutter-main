import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';

Future<void> handleBackgroundMessage(RemoteMessage message) async {
  print('title : ${message.notification!.title}');
  print('body : ${message.notification!.body}');
  print('data : ${message.data}');
}

class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;


  final _localNotifications = FlutterLocalNotificationsPlugin();
  Future<void> initNotificaions() async {
    NotificationSettings? st = await _firebaseMessaging.requestPermission();
    if (st.authorizationStatus.index == 1) {
      return;
    }
    final fCMToken = await _firebaseMessaging.getToken();
    LocalStorageService().FCMtoken = fCMToken;
    initPushNotifications();
    initLocalNotifications();
  }

  FutureOr handleMessage(RemoteMessage? message) {}
  Future initPushNotifications() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    FirebaseMessaging.instance.getInitialMessage().then(handleMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      _localNotifications.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
                "xtent_Android", "xtent_Android_channel",
                channelDescription: "This channel is used for important notifications",
                icon: '@drawable/logo_icon'),
          ),
          payload: jsonEncode(message.toMap()));
    });
  }

  Future initLocalNotifications() async {
    const iOS = DarwinInitializationSettings();
    const android = AndroidInitializationSettings('@drawable/logo_icon');
    const settings = InitializationSettings(android: android, iOS: iOS);
    await _localNotifications.initialize(
      settings,
    );
    if (Platform.isAndroid) {
      final _androidChannel = const AndroidNotificationChannel(
          'xtent_Android_channel', 'xtent_Android Notifications',
          description: 'This channel is used for important notifications',
          importance: Importance.defaultImportance);
      final platform = _localNotifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await platform?.createNotificationChannel(_androidChannel);

    }

  }
}
