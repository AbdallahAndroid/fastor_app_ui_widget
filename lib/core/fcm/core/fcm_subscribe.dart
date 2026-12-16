import 'dart:io';

import 'package:fastor_app_ui_widget/core/cache/save_app.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/core/utils/values/tools_validation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

final _keyAll = "setSubscribeToAllUserFCMBefore";

class FCMSubscribe {
  //---------------------------------------------------------------- all user
  static Future allUserSpecificPlatform() async {
    //check subscribe before
    if (await FCMSubscribe._isSubscribeToAllUserBefore()) {
      // Log.i( "fcm - allUserSpecificPlatform() - isSubscribeToAllUserBefore -  stop !" );
      return;
    }

    //any platform to all
    String keySubscribeAll = "user_type_all";
    if (!await _isApnsReady()) return;
    try {
      await FirebaseMessaging.instance.subscribeToTopic(keySubscribeAll);
      Log.i("fcm - allUserSpecificPlatform() - success key: $keySubscribeAll");
      setSubscribeToAllUserBefore();
    } catch (e) {
      Log.e("fcm - allUserSpecificPlatform() - failed: $e");
    }
  }


  static void setSubscribeToAllUserBefore() {
    SaveApp.setBool(_keyAll, true);
  }

  static Future<bool> _isSubscribeToAllUserBefore() async {
    return SaveApp.getBool(_keyAll);
  }

  //---------------------------------------------------------------- add all

  /**
      backend send me example on 2023-06-18
      `receptionist_userid_${userId}`
   */
  static Future subscribe(String userId) async {
    if (userId == "null" || userId.isEmpty) return;

    String keyUser = "userid_$userId";
    if (!await _isApnsReady()) return;
    try {
      await FirebaseMessaging.instance.subscribeToTopic(keyUser);
      Log.i("fcm - subscribe() - keyUser: $keyUser");
    } catch (e) {
      Log.e("fcm - subscribe() - failed keyUser: $keyUser /error: $e");
    }
  }

  /// call after logout
  static Future removeSubscribe(String userId) async {
    //check FirebaseMessaging.instance.isInitialized() to avoid crash
    bool supportedFcm = await FirebaseMessaging.instance.isSupported();
    Log.i("fcm - removeSubscribe() - supportedFcm: $supportedFcm  ");
    if (supportedFcm == false) {
      Log.i("fcm - removeSubscribe() - supportedFcm stop!  ");
      return;
    }

    //check user id is empty
    if (ToolsValidation.isEmpty(userId)) {
      Log.i("fcm - removeSubscribe() - userId is empty - stop!");
      return;
    }

    //by user id
    String keyUser = "userid_$userId";
    if (!await _isApnsReady()) return;
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(keyUser);
      Log.i("fcm - removeSubscribe() - keyUser: $keyUser");
    } catch (e) {
      Log.e("fcm - removeSubscribe() - failed keyUser: $keyUser /error: $e");
    }
  }

  /// On iOS, topic (un)subscribe throws `apns-token-not-set` until APNs has
  /// delivered a token (late on first launch, absent on some simulators).
  /// Waits briefly for it and skips the call instead of throwing.
  static Future<bool> _isApnsReady() async {
    if (!Platform.isIOS) return true;
    for (int attempt = 0; attempt < 5; attempt++) {
      try {
        if (await FirebaseMessaging.instance.getAPNSToken() != null) {
          return true;
        }
      } catch (_) {}
      await Future.delayed(const Duration(seconds: 1));
    }
    Log.e("fcm - _isApnsReady() - APNs token not available, skipping");
    return false;
  }
}
