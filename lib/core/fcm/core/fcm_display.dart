import 'package:fastor_app_ui_widget/core/constant/env.dart';
import 'package:fastor_app_ui_widget/core/fcm/core/base64_payload_converter.dart';
import 'package:fastor_app_ui_widget/core/fcm/core/fcm_state.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/core/utils/values/tools_validation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'fcm_constants.dart';
import 'fcm_message.dart';


/// Handles pushing local notifications via flutter_local_notifications and
/// managing Android notification channels.
class FcmDisplay {
  const FcmDisplay._();

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  static Future<void> pushLocalNotification(MMessageFcm mFcm) async {
    await deleteOldFcmChannel(mFcm);
    _printSourceDebug(mFcm);

    AndroidNotificationDetails? androidDetail;
    if (DeviceTools.isAndroid()) {
      androidDetail = _androidNotificationDetails(mFcm);
    }

    if (mFcm.receivedStateTypeBackGround) {
      Log.i(
          "fcm - FcmDisplay.pushLocalNotification() - receivedStateTypeBackGround, skipping");
      return;
    }

    FcmState.instance.flutterLocalNotificationsPlugin.show(
      id: mFcm.messageRemote.hashCode,
      title: mFcm.title,
      body: mFcm.body,
      notificationDetails: NotificationDetails(android: androidDetail),
      payload: GeneratePathPayload.generatePathPayloadChooseType(mFcm),
    );
  }

  static Future<void> deleteOldFcmChannel(MMessageFcm mFcm) async {
    final channelId = getFCMGroupId(mFcm).toString();

    if (DeviceTools.isAndroid()) {
      await FcmState.instance.flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.deleteNotificationChannel(channelId: channelId);
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  static AndroidNotificationDetails _androidNotificationDetails(
      MMessageFcm mFcm) {
    final fcmGroupId = getFCMGroupId(mFcm).toString();
    final channel = _generateAndroidChannel(fcmGroupId);

    FcmState.instance.flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()!
        .createNotificationChannel(channel);

    return AndroidNotificationDetails(
      channel.id,
      "Description FCM Group",
      color: AppColors.primary,
      icon: drawableIconAndroid,
      priority: Priority.max,
    );
  }

  static AndroidNotificationChannel _generateAndroidChannel(String channelId) {
    return AndroidNotificationChannel(
      channelId,
      "Description FCM Group",
      importance: Importance.max,
      playSound: true,
    );
  }

  static Future<void> _printSourceDebug(MMessageFcm mFcm) async {
    if (env.isLive) return;

    if (mFcm.receivedStateTypeBackGround) {
      mFcm.title = '${mFcm.title} {background} $editionFCM';
    }
    if (mFcm.receivedStateTypeForGround) {
      mFcm.title = '${mFcm.title} {ForGround} $editionFCM';
    }
    if (mFcm.receivedStateTypeUserClickOnNotification) {
      mFcm.title = '${mFcm.title} {MessageOpenApp} $editionFCM';
    }
    if (mFcm.receivedStateTypeTerminated) {
      mFcm.title = '${mFcm.title} {Terminated} $editionFCM';
    }
  }
}

// ---------------------------------------------------------------------------
// GeneratePathPayload — thin helper; kept as a separate class for clarity.
// ---------------------------------------------------------------------------

class GeneratePathPayload {
  static String generatePathPayloadChooseType(MMessageFcm mFcm) {
    final Map<String, dynamic> jsonDataPayload = mFcm.messageRemote.data;
    return ConverterBase64PayloadHelper.encodeJsonToBase64(jsonDataPayload);
  }
}

// ---------------------------------------------------------------------------
// Data-type helpers — used by FcmDisplay and FcmReceiver.
// ---------------------------------------------------------------------------

int getFCMGroupId(MMessageFcm mFcm) {
  if (mFcm.typeNotifyData == false) return 9999;
  if (isDataType_notify(mFcm) == false) return 9999;
  if (isDataType_location(mFcm) == false) return 9999;
  if (isDataType_mail(mFcm) == false) return 9999;

  final String read = mFcm.messageRemote.data["hashCode"];
  final int groupId = int.parse(read);
  if (ToolsValidation.isZeroInt(groupId)) {
    Log.i("fcm - getFCMGroupId() - error group id is empty");
    return 9999;
  }
  return groupId;
}

bool isDataType_notify(MMessageFcm mFcm) =>
    mFcm.messageRemote.data['type'] == 'notify';

bool isDataType_mail(MMessageFcm mFcm) =>
    mFcm.messageRemote.data['type'] == 'mail';

bool isDataType_location(MMessageFcm mFcm) =>
    mFcm.messageRemote.data['type'] == 'location';
