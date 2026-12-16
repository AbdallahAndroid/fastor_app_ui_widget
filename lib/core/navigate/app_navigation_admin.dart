
import 'package:fastor_app_ui_widget/admin/shared/navigation_dashboard/data/data_source_menu_item.dart';
import 'package:fastor_app_ui_widget/admin/shared/navigation_dashboard/data/menu_tab_entity.dart';
import 'package:fastor_app_ui_widget/admin/shared/navigation_dashboard/navigation_dashboard_main_screen.dart';
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/navigate/navigation_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/custom_widget/dialog/dialog_message_screen_transparent_helper.dart';
import 'package:flutter/material.dart';

class AppNavigationAdmin {


  static void homeDashboard(BuildContext context) {
    var analytics = DataSourceMenuItem.getTabs()[0];
    var nav = NavigationDashboardMainScreen(
      entity: analytics ,
    );
    NavigationTools.pushAndRemoveUntil(context, nav );
  }


  static void navigationToMenuEntity(BuildContext context, MenuTabEntity entity ) {
    Log.i("RouterAdmin - navigationToMenuEntity() - entity: $entity");
    var nav = NavigationDashboardMainScreen(
        entity: entity
    );
    NavigationTools.pushAndRemoveUntilAnimateFade(context, nav );
  }


  static dialogConfirmDelete({
    required BuildContext context,
    required VoidCallback onPressedConfirm,
    String? msg,
  }) {
    DialogMessageScreenTransparentHelper.backgroundBlackTransparentBottomSheet(
      context: context,
      msg: msg ?? "Confirm Delete".tr(),
      titleOk: "No".tr(),
      titleCancel: "Delete".tr(),
      onPressedOk: () {
        Navigator.pop(context);
      },
      onPressedCancel: () {
        Navigator.pop(context);
        onPressedConfirm();
      },
    );
  }

  static void loginAdmin(BuildContext context) {

  }

}