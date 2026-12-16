import 'package:fastor_app_ui_widget/core/cache/user_helper.dart';
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/navigate/app_navigation_admin.dart';
import 'package:fastor_app_ui_widget/core/navigate/app_navigation_helper.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/font_project.dart';
import 'package:fastor_app_ui_widget/core/resource/app_decoration.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/core/tablet_phone_size.dart';
import 'package:fastor_app_ui_widget/admin/shared/navigation_dashboard/cubit/navigation_dashboard_cubit.dart';
import 'package:fastor_app_ui_widget/admin/shared/navigation_dashboard/widget/drawer/widget/body_drawer_header.dart';
import 'package:fastor_app_ui_widget/admin/shared/navigation_dashboard/widget/drawer/widget/body_drawer_listview.dart';
import 'package:fastor_app_ui_widget/admin/shared/navigation_dashboard/widget/drawer/widget/menu_item_tab_widget.dart';
import 'package:fastor_app_ui_widget/custom_widget/camera/photo_picker_widget/shape_name/photo_picker_shape_name_widget.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:flutter/material.dart';

class DrawableMenuCustom  extends Drawer {

  late NavigationDashboardCubit cubit;
  GlobalKey<ScaffoldState> keyDrawerScaffoldState;

  DrawableMenuCustom( this.keyDrawerScaffoldState);

  @override
  Widget build(BuildContext context) {
    cubit = NavigationDashboardCubit.get(context);
    return Directionality(
        textDirection: LangApp.getTextDirection(),
        child: Drawer(
          width:   300.h,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero, // 👈 removes corner rounding
          ),
          backgroundColor: AppColors.dialogDialogDismissAreaTypeNormal,
          child:  ListView(
            padding: EdgeInsets.zero,
            children: [

              /// header
              BodyDrawerHeader(keyDrawerScaffoldState),

              /// tabs drawer
              Container(
                padding: EdgeInsets.symmetric(vertical: 16.h  ),
                color: AppColors.drawerBackgroundCard,
                // color: Colors.green,
                height: DeviceTools.getHeight(context),
                child: BodyDrawerListview(keyDrawerScaffoldState),
              )
            ],
          ),

        )
    );
  }
}
