import 'dart:async';

import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/font_project.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Was built on package:awesome_dialog. That package pulled rive 0.11.17 -> rive_common
/// 0.2.7, whose Android module is compiled against android-31 and builds native code with
/// CMake/NDK; AGP 9 rejects it (CheckAarMetadata, 20 issues). Rebuilt on Flutter's own
/// AlertDialog + showGeneralDialog, so there is no third-party dependency left here.
///
/// Every former call used DialogType.noHeader + AnimType.bottomSlide, so none of the
/// package's decorative headers or icons were in use -- just a rounded card with a title
/// and buttons, sliding up from the bottom. That is what is reproduced below.
///
/// Class name, file name and every method signature are unchanged, so no call site needs
/// to be touched.
class DialogMessageAwesomeHelper {

  static TextStyle get _titleStyle => TextStyle(
        fontSize: 18,
        color: AppColors.black,
        fontFamily: FontProject.w500,
      );

  /// Stands in for AwesomeDialog(animType: AnimType.bottomSlide).show().
  /// Slides the card up from the bottom while the scrim fades in.
  static Future<T?> _showBottomSlide<T>(
    BuildContext context, {
    required bool dismissible,
    required Widget Function(BuildContext dialogContext) builder,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      barrierLabel: 'dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (dialogContext, _, __) => builder(dialogContext),
      transitionBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  /// Rounded card matching awesome_dialog's noHeader look.
  /// [canPop] false blocks the Android back key (was dismissOnBackKeyPress: false).
  static Widget _card({
    required String title,
    required List<Widget> actions,
    required bool canPop,
  }) {
    return PopScope(
      canPop: canPop,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: _titleStyle, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: actions,
      ),
    );
  }

  static Future buttonConfirmCloseApplication(BuildContext context) async {
    Log.i("DialogMessageHelper - buttonConfirmCloseApplication()  ");
    await _showBottomSlide(
      context,
      dismissible: false,
      builder: (dialogContext) => _card(
        canPop: false,
        title: "Confirm Close Application".tr(),
        actions: [
          TextButton(
            onPressed: () => SystemNavigator.pop(),
            child: Text("Close App".tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text("Continue".tr()),
          ),
        ],
      ),
    );
  }

  static Future buttonDownloadAgainOrCancel(
    BuildContext context, {
    required String msg,
    required Function() btnOkOnPressed,
    required Function() btnCancelOnPressed,
  }) async {
    Log.i("DialogMessageHelper - buttonDownloadAgainOrCancel() - msg: $msg");
    await _showBottomSlide(
      context,
      dismissible: false,
      builder: (dialogContext) => _card(
        canPop: false,
        title: msg,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              btnCancelOnPressed();
            },
            child: Text("Cancel".tr()),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              btnOkOnPressed();
            },
            child: Text("Download Again".tr()),
          ),
        ],
      ),
    );
  }

  static Future messageWithOptionalCancel(
    BuildContext context, {
    required String msg,
    Function()? btnOkOnPressed,
  }) async {
    Log.i("DialogMessageHelper - messageWithOptionalCancel() - msg: $msg");
    await _showBottomSlide(
      context,
      dismissible: true,
      builder: (dialogContext) => _card(
        canPop: true,
        title: msg,
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              if (btnOkOnPressed != null) btnOkOnPressed();
            },
            child: Text("Ok".tr()),
          ),
        ],
      ),
    );
  }

  static void info(BuildContext context, String msg) {
    justMessage(context, msg);
  }

  // NOTE: in the awesome_dialog version, justMessage() and success() built an
  // AwesomeDialog but never called .show() on it, so both were already no-ops and
  // nothing appeared on screen. That behaviour is kept deliberately -- making them
  // show a dialog now would pop up messages all over the app that were never
  // showing before. To activate either one, call _showBottomSlide the same way
  // messageWithOptionalCancel does.
  static void justMessage(BuildContext context, String msg) {
    Log.i("DialogMessageHelper - justMessage() - msg: $msg");
  }

  static void success(BuildContext context, String msg) {
    Log.i("DialogMessageHelper - success() - msg: $msg");
  }

}
