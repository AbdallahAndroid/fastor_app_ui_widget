import 'package:fastor_app_ui_widget/core/cache/save_app.dart';
import 'package:fastor_app_ui_widget/core/cache/user_helper.dart';
import 'package:fastor_app_ui_widget/core/fcm/core/base64_payload_converter.dart';
import 'package:fastor_app_ui_widget/core/fcm/core/fcm_state.dart';
import 'package:fastor_app_ui_widget/core/navigate/app_navigation_helper.dart';
import 'package:fastor_app_ui_widget/core/network/parse/api_parser_app.dart';
import 'package:fastor_app_ui_widget/core/utils/globa/global_app.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';


/// Holds a single FCM deep-link action that needs to be executed after a
/// user-panel switch triggers an app restart via splash.
///
/// Flow:
///   1. Notification arrives → panel differs → [PendingFcmAction.set] stores
///      the target action, then the app navigates to splash.
///   2. Splash routes to the new user's home (MainNavigationShell).
///   3. MainNavigationShell.initState checks [PendingFcmAction.hasPending] and,
///      post-frame, calls [consumeAndExecutePending fcmAction], which
///      [PendingFcmAction.consume]s the action and opens the target screen.
class PendingFcmAction {
  PendingFcmAction._();

  static String? _type;
  static int? _targetId;

  /// Returns true when a pending action is waiting to be executed.
  static bool hasPending() => _type != null;

  /// Store the FCM action and its associated IDs for deferred execution.
  static void set(String  type, int targetId ) {
    _type = type;
    _targetId = targetId;
  }

  /// Returns the stored action and IDs, then clears them.
  /// Returns null if nothing is pending.
  static ({String action, int objectId})? consume() {
    if (_type == null) return null;
    final result = (
      action: _type!,
      objectId: _targetId ?? 0,
    );
    _type = null;
    _targetId = null;
    return result;
  }
}

/// Handles all FCM-triggered navigation decisions.
class FcmNavigator {
  const FcmNavigator._();

  /// `data.type` of a new valuation chat message; `data.target` is the
  /// valuation request id.
  static const String _typeChatValuationDetail = 'chat_valuation_detail';

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Entry point after any notification is tapped or arrives terminated/opened.
  static Future<void> handleNotificationClick(
      Map<String, dynamic>? json) async {
    if (resolveContext() == null) {
      Log.i(
          "fcm - FcmNavigator.handleNotificationClick() - context == null - stop");
      return;
    }

    SaveApp.init();

    if (json == null) {
      // FcmState.instance.contextFcm!.pushNotificationsScreen();
      return;
    }

    final String type = makeString(json["type"]);
    final int requestId = makeInt(json["target"]);

    if (UserHelper.isGuestNoWait()) {
      AppNavigationHelper.notificationFromFcm(FcmState.instance.contextFcm!);
      return;
    }

     chooseSwitchPage(type, requestId );
  }

  /// Called from the Android local notification plugin callback when the user
  /// taps a foreground-pushed notification.
  static void onPayloadFromAndroidForeground(String? payload) {
    if (payload == null) {
      Log.i(
          "fcm - FcmNavigator.onPayloadFromAndroidForeground() - payload == null - stop");
      return;
    }
    Log.i(
        "fcm - FcmNavigator.onPayloadFromAndroidForeground() - payload found data");
    _clickNotificationHappened(payload);
  }

  /// Called from the iOS foreground path when the user taps a notification banner.
  static void onPayloadFromIosForeground(mFcm) {
    Log.i("fcm - FcmNavigator.onPayloadFromIosForeground()");
    _clickNotificationHappened("");
  }

  /// Resolves a usable [BuildContext] for FCM navigation and cubit lookups.
  ///
  /// Always prefers the root navigator's context (AppRouter.appNavigatorKey):
  /// it sits BELOW GoRouter's InheritedGoRouter, so `context.pushNamed` works.
  /// The ScaffoldMessenger context (GlobalApp.getContexts) sits ABOVE the
  /// router, so pushing from it throws "No GoRouter found in context" — it is
  /// only used as a last fallback when the navigator is not built yet.
  static BuildContext? resolveContext() {
    final s = FcmState.instance;
    final navigatorContext = GlobalApp.getNavigatorContext();
    if (navigatorContext != null && navigatorContext.mounted) {
      s.contextFcm = navigatorContext;
    } else if (s.contextFcm == null || s.contextFcm?.mounted != true) {
      s.contextFcm = GlobalApp.getContexts();
    }
    return s.contextFcm;
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  /// Handles a tap on a local-notification (Android foreground or local push).
  static void _clickNotificationHappened(String base64Payload) {
    Log.i(
        "fcm - FcmNavigator._clickNotificationHappened() - base64Payload found data");

    FcmState.instance.notificationPayloadBase64 = null;

    final json = ConverterBase64PayloadHelper.parseBase64ToJson(base64Payload);

    final last = FcmState.instance.lastMessageFcmReceived;
    if (last == null) {
      Log.i(
          "fcm - FcmNavigator._clickNotificationHappened() - lastMessageFcmReceived == null - stop");
      return;
    }

    Log.i(
        "fcm - FcmNavigator._clickNotificationHappened() - lastMessageFcmReceived: $last");
    if (last.receivedStateTypeForGround || last.receivedStateTypeTerminated) {
      FcmState.instance.payloadJsonPending = json;
      handleNotificationClick(FcmState.instance.payloadJsonPending);
      FcmState.instance.clearPendingPayload();
    }
  }


  static void chooseSwitchPage(String type, int target   ) {
    Log.i(
        "fcm - FcmNavigator._chooseSwitchPage() - type: ${type}, target: $target");
    // FcmState.instance.contextFcm!.pushNotificationsScreen();

      switch (type) {
        case _typeChatValuationDetail:

          if (target == 0) return ;
          Log.i(
              "fcm - FcmNavigator._openByType() - type: $type /requestId: $target");
          // My Requests tab -> request details -> chat tab.
          AppNavigationHelper.notificationFromFcm( FcmState.instance.contextFcm! );
          return ;
        default:
          AppNavigationHelper.notificationMainPage( FcmState.instance.contextFcm! );
          return;
    }
  }
}

// ---------------------------------------------------------------------------
// Top-level façades — kept so existing call sites compile unchanged.
// ---------------------------------------------------------------------------


/// Thin façades retained for call sites in fcm_receiver.dart and fcm_service.dart.
Future<void> setupClickNotificationOnForegroundAndroid(String? payload) async =>
    FcmNavigator.onPayloadFromAndroidForeground(payload);
 
 
