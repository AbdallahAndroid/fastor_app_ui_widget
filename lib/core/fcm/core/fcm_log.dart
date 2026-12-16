import 'dart:developer' as developer;

import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:firebase_messaging/firebase_messaging.dart';


/// Dedicated, self-contained logger for the FCM/push-notification flow.
///
/// Routes through `dart:developer`'s `log()` (not `print()`), so entries:
/// - appear reliably in the IDE Debug Console and DevTools' Logging view,
/// - survive Android logcat's line-length truncation (FCM RemoteMessage
///   strings are long), and
/// - are filterable by the `FCM` name tag.
///
/// Intentionally does NOT depend on the shared `Log` utility so changes here
/// never ripple into the rest of the app.
void fcmLog(String message) {
  developer.log(message, name: 'FCM', time: DateTime.now());
}

/// Logs all fields of a [RemoteMessage] through [Log.i].
/// Folded in from general/m/PrintInDataFCM.dart (printRemoteMessage).
void fcmLogRemoteMessage(RemoteMessage messageRemote) {
  //messageRemote.notification
  if (messageRemote.notification != null) {
    Log.i("fcm - print() - title: ${messageRemote.notification!.title}");
    Log.i("fcm - print() - body: ${messageRemote.notification!.body}");
  }

  //print data
  Log.i("fcm - print() - data: ${messageRemote.data}");

  //print general info
  Log.i("fcm - print() - hashCode: ${messageRemote.hashCode}");
  Log.i("fcm - print() - messageId: ${messageRemote.messageId}");
  Log.i("fcm - print() - senderId: ${messageRemote.senderId}");
  Log.i("fcm - print() - threadId: ${messageRemote.threadId}");
  Log.i("fcm - print() - ttl: ${messageRemote.ttl}");
  Log.i("fcm - print() - sentTime: ${messageRemote.sentTime}");
  Log.i("fcm - print() - collapseKey: ${messageRemote.collapseKey}");
}
