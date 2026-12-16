import 'package:fastor_app_ui_widget/core/fcm/core/fcm_message.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';


class FcmState {
  FcmState._();
  static final FcmState instance = FcmState._();

  BuildContext? contextFcm;

  MMessageFcm? lastMessageFcmReceived;

  /// Tracks the messageId of the last notification the user explicitly
  /// opened/tapped. Kept separate from [lastMessageFcmReceived] so that
  /// foreground/background received-messages do not falsely block navigation.
  String? lastOpenedNotificationId;

  Map<String, dynamic>? payloadJsonPending;

  // Typo in original name intentionally corrected here.
  RemoteMessage? initialMessageAppTerminatedData;

  // Assume terminated until the first AppLifecycleState.resumed fires.
  bool isStateFromTerminated = true;

  bool isFoundIssueInInstallingFirebase = false;

  FirebaseMessaging? messagingInstance;

  String? notificationPayloadBase64;

  int? notificationPayloadIdStatic;

  /// Plugin instance used by FcmService setup and FcmDisplay push calls.
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  void clearPendingPayload() {
    payloadJsonPending = null;
  }
}
