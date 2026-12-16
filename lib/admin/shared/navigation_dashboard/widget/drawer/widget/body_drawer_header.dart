
import 'package:fastor_app_ui_widget/core/utils/size/notch_bar_size_helper.dart';
import 'package:flutter/material.dart';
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
import 'package:fastor_app_ui_widget/admin/shared/navigation_dashboard/widget/drawer/widget/menu_item_tab_widget.dart';
import 'package:fastor_app_ui_widget/custom_widget/camera/photo_picker_widget/shape_name/photo_picker_shape_name_widget.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:flutter/material.dart';

class BodyDrawerHeader extends StatelessWidget {

  late NavigationDashboardCubit cubit;
  GlobalKey<ScaffoldState> keyDrawerScaffoldState;

  BodyDrawerHeader( this.keyDrawerScaffoldState);

  @override
  Widget build(BuildContext context) {
    cubit = NavigationDashboardCubit.get(context);

    return Container(
      decoration: AppDecoration.drawerHeader(),
      child:  Stack(
        children: [
          
          contentUIHeader(context),
          
          /// logout 
          tabLogout(context)
        ],
      ),
    );
  }

  contentUIHeader(BuildContext context) {
    return   GestureDetector(
        child: Container(
          width: DeviceTools.getWidth(context),
          alignment: Alignment.center,
          color: Colors.transparent,
          height:   170.h + NotchBarSizeHelper.getTop(context),
          // margin: EdgeInsets.all( 16.h ),
          child:  Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              SizedBox( height:  NotchBarSizeHelper.getTop(context),),

              /// photo
              PhotoPickerShapeNameWidget(
                width:    100.h ,
                placeholderAssetName: "assets/logo/placeholder_logo_white.png",
                username: UserHelper.getUserName(),
                imageUrlPreviousSelected: UserHelper.getImageUrl(),
                isModePreviousOnly: true,
                photoCallback: ( xFile ){},
              ),
              SizedBox( height: 6.h ,),

              /// username
              TextApp(  UserHelper.getUserNameNullable()??"Dashboard".tr(),
                fontSize: 20.h,
                color: AppColors.white,
                fontFamily: FontProject.w500,
              ),
              // SizedBox( height: 16.h ,),
            ],
          ),
        ),

        onTap: () {
          AppNavigationAdmin.homeDashboard(context);
          // cubit.dismissDrawer( index: 0, keyDrawerScaffoldState: keyDrawerScaffoldState);
        },

    );
  }

  
  tabLogout(BuildContext context) {
    return GestureDetector(
      onTap: (){
        if(DeviceTools.isPlatformWeb() ) {
          UserHelper.logout().then( (t){
            AppNavigationAdmin.loginAdmin(context);
          });

          return;
        }
        AppNavigationHelper.profileMain(context);
      },
      child: Container(
        color: Colors.transparent,
        margin: EdgeInsets.only(top: NotchBarSizeHelper.getTop(context)),
        padding: EdgeInsets.all( 16.h ),
        child: Icon( Icons.login_outlined, color: AppColors.white, size: 24.h ,),
      ),
    );
  }

}