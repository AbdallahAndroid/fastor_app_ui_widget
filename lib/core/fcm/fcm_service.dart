import 'package:fastor_app_ui_widget/core/fcm/core/fcm_constants.dart';
import 'package:fastor_app_ui_widget/core/fcm/core/fcm_log.dart';
import 'package:fastor_app_ui_widget/core/fcm/fcm_navigation.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:fastor_app_ui_widget/core/cache/save_app.dart';
import 'package:fastor_app_ui_widget/core/cache/user_helper.dart';
import 'package:fastor_app_ui_widget/core/fcm/core/base64_payload_converter.dart';
import 'package:fastor_app_ui_widget/core/fcm/core/fcm_state.dart';
import 'package:fastor_app_ui_widget/core/navigate/app_navigation_helper.dart';
import 'package:fastor_app_ui_widget/core/network/parse/api_parser_app.dart';
import 'package:fastor_app_ui_widget/core/utils/globa/global_app.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:flutter/widgets.dart';

import 'core/fcm_receiver.dart';
import 'core/fcm_subscribe.dart';




/// Orchestrates FCM initialisation: listeners → token → permissions → badge
/// → subscribe → flutter_local_notifications → terminated-message check.
class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();


  Future<void> setup(BuildContext context ) async {
    fcmLog("fcm - FcmService.setup()");
    await _initializeIfNeeded();
    await FcmReceiver.checkAppTerminated();
    _consumeAndExecutePendingFcmAction(context);
  }

  // ---------------------------------------------------------------------------
  // Private
  // ---------------------------------------------------------------------------


  void _consumeAndExecutePendingFcmAction(BuildContext context) {
    final pending = PendingFcmAction.consume();
    if (pending == null) return;

    FcmState.instance.contextFcm = context;

    Log.i(
        "fcm - consumeAndExecutePendingFcmAction() - action: ${pending.action} /objectId: ${pending.objectId}");
    FcmNavigator.chooseSwitchPage(pending.action, pending.objectId );
  }

  Future<void> _initializeIfNeeded() async {
    if (FcmState.instance.messagingInstance != null) {
      fcmLog(
          "fcm - FcmService._initializeIfNeeded() - already initialized - stop");
      return;
    }

    await _setupFirebaseMessage();
    await _setupLocalNotifications();
  }

  Future<void> _setupFirebaseMessage() async {
    fcmLog("fcm - FcmService._setupFirebaseMessage() - start");

    FcmState.instance.messagingInstance = FirebaseMessaging.instance;

    await _requestPermission();

    // Register listeners before fetching the token so that a getToken()
    // failure never disables the foreground/background/open-app handlers.
    await FcmReceiver.registerForegroundListener();
    await FcmReceiver.registerBackgroundListener();
    await FcmReceiver.registerMessageOpenedListener();

    await _tokenListener();
    if (FcmState.instance.isFoundIssueInInstallingFirebase) {
      fcmLog(
          "fcm - FcmService._setupFirebaseMessage() - isFoundIssueInInstallingFirebase stop!");
      return;
    }

    await _badgeSetting();
    await FCMSubscribe.allUserSpecificPlatform();
  }

  Future<void> _tokenListener() async {
    // Drop the token persisted in plaintext by older versions.
    await SaveApp.prefs?.remove(ConstantFCM.fcm_token);

    String? currentToken;
    try {
      currentToken = await FirebaseMessaging.instance.getToken();
    } catch (e) {
      fcmLog("fcm - FcmService._tokenListener() - exception: $e");
      FcmState.instance.isFoundIssueInInstallingFirebase = true;
      return;
    }

    fcmLog(
        "fcm - FcmService._tokenListener() - token: ${currentToken}");
  }

  Future<void> _requestPermission() async {
    final NotificationSettings settings =
        await FcmState.instance.messagingInstance!.requestPermission(
      alert: true,
      badge: true,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      fcmLog(
          "fcm - FcmService._requestPermission() - declined or not accepted");
    }
  }

  Future<void> _badgeSetting() async {
    try {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      fcmLog("fcm - FcmService._badgeSetting() - e: $e");
    }
  }

  Future<void> _setupLocalNotifications() async {
    final plugin = FcmState.instance.flutterLocalNotificationsPlugin;

    final NotificationAppLaunchDetails? launchDetails =
        await plugin.getNotificationAppLaunchDetails();

    if (launchDetails?.didNotificationLaunchApp ?? false) {
      FcmState.instance.notificationPayloadBase64 =
          launchDetails!.notificationResponse!.payload;
      final int? newPayloadId = launchDetails.notificationResponse!.id;

      if (FcmState.instance.notificationPayloadBase64 == null) {
        fcmLog(
            "fcm - FcmService._setupLocalNotifications() - didNotificationLaunchApp - payload == null - stop");
        return;
      }

      fcmLog(
          "fcm - FcmService._setupLocalNotifications() - didNotificationLaunchApp - payload: ${FcmState.instance.notificationPayloadBase64}");
      fcmLog(
          "fcm - FcmService._setupLocalNotifications() - newPayloadId: $newPayloadId");

      final bool alreadyClickedBefore =
          newPayloadId == FcmState.instance.notificationPayloadIdStatic;
      if (alreadyClickedBefore) {
        fcmLog(
            "fcm - FcmService._setupLocalNotifications() - alreadyClickedBefore - stop");
        return;
      }

      FcmState.instance.notificationPayloadIdStatic = newPayloadId;
      await setupClickNotificationOnForegroundAndroid(
          FcmState.instance.notificationPayloadBase64);
    }

    final DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('notification_icon');
    final InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse: _onNotificationTapped,
    );

    const AndroidNotificationChannel defaultChannel =
        AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
      playSound: true,
    );

    if (DeviceTools.isAndroid()) {
      await plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()!
          .createNotificationChannel(defaultChannel);
    }
  }
}

/// Called by flutter_local_notifications when the user taps a local notification.
void _onNotificationTapped(NotificationResponse details) async {
  fcmLog('fmc - _onNotificationTapped - NotificationResponse: $details');
  FcmState.instance.notificationPayloadBase64 = details.payload;
  await setupClickNotificationOnForegroundAndroid(
      FcmState.instance.notificationPayloadBase64);
}

// ---------------------------------------------------------------------------
// Public façade — external callers use this; my_app.dart assigns
// isStateFromTerminated as a simple top-level variable.
// ---------------------------------------------------------------------------


/// Top-level getter/setter façade so that [my_app.dart:120]'s
///   `isStateFromTerminated = false;`
/// compiles without any change to that file.
bool get isStateFromTerminated => FcmState.instance.isStateFromTerminated;
set isStateFromTerminated(bool v) =>
    FcmState.instance.isStateFromTerminated = v;
