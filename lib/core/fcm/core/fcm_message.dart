import 'package:fastor_app_ui_widget/core/fcm/core/base64_payload_converter.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Describes at which point in the notification lifecycle this message was
/// first observed by the app.
enum FcmReceivedFrom {
  foreground,
  background,
  terminated,
  userTap,
}

class MMessageFcm {
  RemoteMessage messageRemote;

  MMessageFcm(this.messageRemote);

  // Single enum field replaces the four separate bool flags.
  FcmReceivedFrom? receivedFrom;

  // Backward-compatible bool getters so internal callers can migrate cleanly.
  bool get receivedStateTypeForGround =>
      receivedFrom == FcmReceivedFrom.foreground;
  bool get receivedStateTypeBackGround =>
      receivedFrom == FcmReceivedFrom.background;
  bool get receivedStateTypeTerminated =>
      receivedFrom == FcmReceivedFrom.terminated;
  bool get receivedStateTypeUserClickOnNotification =>
      receivedFrom == FcmReceivedFrom.userTap;

  // Setters kept so existing assignment sites compile without modification.
  set receivedStateTypeForGround(bool v) {
    if (v) receivedFrom = FcmReceivedFrom.foreground;
  }

  set receivedStateTypeBackGround(bool v) {
    if (v) receivedFrom = FcmReceivedFrom.background;
  }

  set receivedStateTypeTerminated(bool v) {
    if (v) receivedFrom = FcmReceivedFrom.terminated;
  }

  set receivedStateTypeUserClickOnNotification(bool v) {
    if (v) receivedFrom = FcmReceivedFrom.userTap;
  }

  //type
  bool typeNotifyNotification = false;
  bool typeNotifyData = false;
  bool isHideNotification = false;

  String title = "";
  String body = "";

  @override
  String toString() {
    return 'MMessageFcm{messageRemote: $messageRemote,'
        ' receivedFrom: $receivedFrom,'
        ' typeNotifyNotification: $typeNotifyNotification,'
        ' typeNotifyData: $typeNotifyData,'
        ' typeSocketData: $isHideNotification,'
        ' title: $title,'
        ' body: $body,'
        ' data: ${messageRemote.data}';
  }

  String? getBase64Payload() {
    return ConverterBase64PayloadHelper.encodeJsonToBase64(messageRemote.data);
  }
}

extension RemoteMessageX on RemoteMessage {
  /// True for any push about an automated call (new, re-called, decided).
  bool get isAutomatedCall => data['object_type'] == 'AutomatedCall';
}
