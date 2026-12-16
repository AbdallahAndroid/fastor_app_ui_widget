import 'dart:async';

import 'package:fastor_app_ui_widget/core/fcm/core/fcm_display.dart';
import 'package:fastor_app_ui_widget/core/fcm/fcm_navigation.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/core/utils/values/tools_validation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'base64_payload_converter.dart';
import 'fcm_log.dart';
import 'fcm_message.dart';
import 'fcm_state.dart';

// Background handler must be top-level — Firebase looks it up by symbol in
// a separate isolate and cannot resolve instance/static methods.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(
    RemoteMessage messageRemote) async {
  fcmLog(
      "fcm - _firebaseMessagingBackgroundHandler() - messageRemote $messageRemote");
  await Firebase.initializeApp();
  await FcmReceiver.handleBackground(messageRemote);
}

/// Registers all Firebase Messaging listeners and processes incoming messages.
class FcmReceiver {
  FcmReceiver._();

  // ---------------------------------------------------------------------------
  // Listener registration
  // ---------------------------------------------------------------------------

  static Future<void> registerForegroundListener() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage messageRemote) async {
      fcmLog(
          "fcm - FcmReceiver._handleForeground() - RemoteMessage: $messageRemote");

      final msg = MMessageFcm(messageRemote);
      msg.receivedStateTypeForGround = true;
      FcmState.instance.lastMessageFcmReceived = msg;

      await _readContentAndType(msg);
      await _decidePushOrEvent(msg);
      await _refreshNotificationBadgeCounter();
    });
  }

  static Future<void> registerBackgroundListener() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);
    } catch (e) {
      fcmLog("fcm - FcmReceiver.registerBackgroundListener() - e $e");
    }
  }

  static Future<void> registerMessageOpenedListener() async {
    FirebaseMessaging.onMessageOpenedApp.listen(_handleOpened);
  }

  static Future<void> checkAppTerminated() async {
    FcmState.instance.messagingInstance ??= FirebaseMessaging.instance;

    if (FcmState.instance.messagingInstance == null) return;

    FcmState.instance.initialMessageAppTerminatedData =
        await FcmState.instance.messagingInstance!.getInitialMessage();

    final initial = FcmState.instance.initialMessageAppTerminatedData;
    if (initial == null) return;

    fcmLog(
        "fcm - FcmReceiver.checkAppTerminated() - getInitialMessage() - value: $initial");

    await Firebase.initializeApp();

    final newFcm = MMessageFcm(initial);
    if (_isDuplicateMessage(newFcm)) {
      fcmLog("fcm - FcmReceiver.checkAppTerminated() - avoidDuplicatedMessage");
      return;
    }

    final msg = MMessageFcm(initial);
    msg.receivedStateTypeTerminated = true;
    FcmState.instance.lastMessageFcmReceived = msg;

    await _readContentWithoutPush(msg);

    final base64Payload = msg.getBase64Payload();
    FcmState.instance.payloadJsonPending =
        ConverterBase64PayloadHelper.parseBase64ToJson(base64Payload ?? "");
    FcmNavigator.handleNotificationClick(FcmState.instance.payloadJsonPending);
    FcmState.instance.clearPendingPayload();
  }

  // ---------------------------------------------------------------------------
  // Called by the top-level background handler
  // ---------------------------------------------------------------------------

  static Future<void> handleBackground(RemoteMessage messageRemote) async {
    final newFcm = MMessageFcm(messageRemote);
    if (_isDuplicateMessage(newFcm)) {
      fcmLog("fcm - FcmReceiver.handleBackground() - avoidDuplicatedMessage");
      return;
    }

    final msg = MMessageFcm(messageRemote);
    msg.receivedStateTypeBackGround = true;
    FcmState.instance.lastMessageFcmReceived = msg;

    if (_isAppTerminated) {
      await _readContentWithoutPush(msg);
    } else {
      await _readContentAndType(msg);
      await _decidePushOrEvent(msg);
    }
  }

  // ---------------------------------------------------------------------------
  // Private handlers
  // ---------------------------------------------------------------------------

  static Future<void> _handleOpened(RemoteMessage messageRemote) async {
    fcmLog("fcm - FcmReceiver._handleOpened() - RemoteMessage: $messageRemote");

    await Firebase.initializeApp();

    final newFcm = MMessageFcm(messageRemote);

    // Compare against last OPENED notification id, not lastMessageFcmReceived,
    // to avoid the foreground/background message falsely blocking iOS navigation.
    final alreadyOpened = FcmState.instance.lastOpenedNotificationId != null &&
        FcmState.instance.lastOpenedNotificationId ==
            newFcm.messageRemote.messageId;
    if (alreadyOpened) {
      fcmLog("fcm - FcmReceiver._handleOpened() - avoidDuplicatedMessage");
      return;
    }

    newFcm.receivedStateTypeUserClickOnNotification = true;
    FcmState.instance.lastMessageFcmReceived = newFcm;
    FcmState.instance.lastOpenedNotificationId = newFcm.messageRemote.messageId;

    await _readContentWithoutPush(newFcm);

    final base64Payload = newFcm.getBase64Payload();
    FcmState.instance.payloadJsonPending =
        ConverterBase64PayloadHelper.parseBase64ToJson(base64Payload ?? "");
    FcmNavigator.handleNotificationClick(FcmState.instance.payloadJsonPending);
    FcmState.instance.clearPendingPayload();
  }

  // ---------------------------------------------------------------------------
  // Read / type helpers
  // ---------------------------------------------------------------------------

  static Future<void> _readContentAndType(MMessageFcm mFcm) async {
    await _setTypeFCM(mFcm);
    await _readContent(mFcm);
  }

  static Future<void> _readContentWithoutPush(MMessageFcm mFcm) async {
    await _setTypeFCM(mFcm);
    await _readContent(mFcm);
  }

  static Future<void> _setTypeFCM(MMessageFcm mFcm) async {
    if (mFcm.messageRemote.data.isNotEmpty) {
      mFcm.typeNotifyData = true;
    }
    if (mFcm.messageRemote.notification != null) {
      mFcm.typeNotifyNotification = true;
    }
    if (mFcm.isHideNotification) {
      mFcm.typeNotifyNotification = false;
    }
  }

  static Future<void> _readContent(MMessageFcm mFcm) async {
    if (mFcm.messageRemote.data.isNotEmpty) {
      await _readDataPayloadContent(mFcm);
    }
    if (mFcm.messageRemote.notification != null) {
      await _mapMFcmWithNotification(mFcm);
    }
    if (mFcm.isHideNotification) {
      mFcm.typeNotifyNotification = false;
    }

    fcmLogRemoteMessage(mFcm.messageRemote);

    Log.i(
        "readTypeNotification() - isHideNotification: ${mFcm.isHideNotification}");
    Log.i(
        "readTypeNotification() - typeNotifyNotification: ${mFcm.typeNotifyNotification}");
    Log.i("fcm - readTypeNotification() - typeNotifyData: ${mFcm.typeNotifyData}");
  }

  static Future<void> _readDataPayloadContent(MMessageFcm mFcm) async {
    mFcm.title = mFcm.messageRemote.data['title'] ?? "";
    mFcm.body = mFcm.messageRemote.data['body'] ?? "";

    try {
      final String result =
          mFcm.messageRemote.data['isHideNotification'].toString();
      mFcm.isHideNotification = result.toLowerCase() == 'true';
    } catch (e) {
      Log.i("fcm - readDataPayloadContent() - e: $e");
    }
  }

  static Future<void> _mapMFcmWithNotification(MMessageFcm mFcm) async {
    mFcm.title = mFcm.messageRemote.notification!.title!;
    mFcm.body = mFcm.messageRemote.notification!.body!;
  }

  // ---------------------------------------------------------------------------
  // Decision: push local notification or fire socket event
  // ---------------------------------------------------------------------------

  static Future<void> _decidePushOrEvent(MMessageFcm mFcm) async {
    if (DeviceTools.isIOS()) {
      await _decidePushOrEventIos(mFcm);
      return;
    }
    if (DeviceTools.isAndroid()) {
      await _decidePushOrEventAndroid(mFcm);
    }
  }

  static Future<void> _decidePushOrEventAndroid(MMessageFcm mFcm) async {
    if (!mFcm.isHideNotification) {
      await FcmDisplay.pushLocalNotification(mFcm);
    }
    await _eventData(mFcm);
  }

  static Future<void> _decidePushOrEventIos(MMessageFcm mFcm) async {
    if (mFcm.isHideNotification == false) {
      Log.i("fcm - FcmReceiver._decidePushOrEvent_ios() - _iosSetupNotification");
      await _iosSetupNotification(mFcm);
    } else {
      Log.i("fcm - FcmReceiver._decidePushOrEvent_ios() - eventData only");
      await _eventData(mFcm);
    }
  }

  static Future<void> _iosSetupNotification(MMessageFcm mFcm) async {
    // When the user tapped the notification banner on iOS, navigate directly.
    if (mFcm.receivedStateTypeUserClickOnNotification) {
      FcmNavigator.onPayloadFromIosForeground(mFcm);
      await _eventData(mFcm);
      return;
    }
    // iOS shows the notification automatically — no local push needed.
  }

  static Future<void> _eventData(MMessageFcm mFcm) async {
    Log.i("fcm - eventData - mFcm: $mFcm");

    if (mFcm.receivedStateTypeUserClickOnNotification &&
        mFcm.receivedStateTypeBackGround == false) {
      final base64Payload = mFcm.getBase64Payload();
      if (ToolsValidation.isValid(base64Payload)) {
        FcmState.instance.payloadJsonPending =
            ConverterBase64PayloadHelper.parseBase64ToJson(base64Payload!);
        FcmNavigator.handleNotificationClick(
            FcmState.instance.payloadJsonPending);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Badge counter
  // ---------------------------------------------------------------------------

  static Future<void> _refreshNotificationBadgeCounter() async {
    FcmNavigator.resolveContext();
    final ctx = FcmState.instance.contextFcm;
    fcmLog(
        "fcm - FcmReceiver._refreshNotificationBadgeCounter() - contextFcm: $ctx");
    if (ctx == null) return;
    if (!ctx.mounted) return;
    // NotificationsCubit.get(ctx).getCounterNotReadNotification();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static bool get _isAppTerminated => FcmState.instance.isStateFromTerminated;

  static bool _isDuplicateMessage(MMessageFcm newFcm) {
    final last = FcmState.instance.lastMessageFcmReceived;
    return last != null &&
        newFcm.messageRemote.messageId == last.messageRemote.messageId;
  }
}

// ---------------------------------------------------------------------------
// Legacy top-level façades — kept so existing call sites compile unchanged.
// ---------------------------------------------------------------------------

Future<void> receiverStateOnBackground() async =>
    FcmReceiver.registerBackgroundListener();

Future<void> receiverStateOnForGround() async =>
    FcmReceiver.registerForegroundListener();

Future<void> receiverStateOnMessageOpenApp() async =>
    FcmReceiver.registerMessageOpenedListener();

Future<void> checkAppTerminated() async => FcmReceiver.checkAppTerminated();

Future<void> refreshNotificationBadgeCounter() async =>
    FcmReceiver._refreshNotificationBadgeCounter();
