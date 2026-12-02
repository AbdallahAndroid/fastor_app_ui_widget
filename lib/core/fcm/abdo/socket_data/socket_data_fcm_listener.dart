import 'package:fastor_app_ui_widget/core/fcm/abdo/fcm_register.dart';
import 'package:fastor_app_ui_widget/core/fcm/abdo/click_on_notification/fcm_navigate_to_specific_page.dart';
import 'package:fastor_app_ui_widget/core/fcm/abdo/click_on_notification/converter_base64_payload_helper.dart';
import 'package:fastor_app_ui_widget/core/fcm/maqsafy_navigation/maqsafy_navigation.dart';

import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/core/fcm/abdo/general/m/m_fcm.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/core/utils/values/tools_validation.dart';




   Future eventData(MMessageFcm mFcm ) async {
    Log.i( "eventData- mFcm: " + mFcm.toString() );

     if ( mFcm.receivedStateTypeUserClickOnNotification
         && mFcm.receivedStateTypeBackGround == false  ) {
       var base64Payload =   mFcm.getBase64Payload();
       if( ToolsValidation.isValid(base64Payload ) ) {
         payloadJsonPending =  ConverterBase64PayloadHelper.parseBase64ToJson(base64Payload!);
         whatToFoAfterClickOnNotification(payloadJsonPending);
       }
     }


   }


