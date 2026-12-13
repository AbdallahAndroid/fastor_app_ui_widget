import 'package:fastor_app_ui_widget/core/fcm/abdo/fcm_register.dart';

bool isFoundPendingPayloadAfterOpenMain(){
  return payloadJsonPending != null;
}


clearPendingPayloadAfterUse(){
  payloadJsonPending = null;
}