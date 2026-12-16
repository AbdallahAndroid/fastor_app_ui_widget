import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/navigate/app_navigation_admin.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/custom_widget/button/button_app.dart';
import 'package:flutter/material.dart';

class ButtonsAdminBar extends StatelessWidget {


  bool isShowButtonDelete;
  final VoidCallback onPressedConfirmDelete;
  final VoidCallback onPressedEdit;
  bool? isShowButtonSave;
  Widget? leftWidget;
  String? titleDelete;

  ButtonsAdminBar({
    required this.isShowButtonDelete,
    required this.onPressedEdit,
    required this.onPressedConfirmDelete,
    this.leftWidget,
    this.isShowButtonSave = true  ,
    this.titleDelete,
}) {

    isShowButtonSave ??= true ;
  }

  @override
  Widget build(BuildContext context) {
    return  Container(
      width: DeviceTools.getWidth(context),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [


          if(leftWidget != null ) leftWidget!,
          if(isShowButtonSave! ) ButtonApp("Save".tr(),
                ()  => onPressedEdit(),
            width: AppDimension.adminButtonWidth ,
            background: AppColors.primary,
          ),


          if( isShowButtonDelete )ButtonApp(titleDelete??"Delete".tr(),
                () async {

              dialogConfirmDelete(context);

            },
            width: AppDimension.adminButtonWidth ,
            background: AppColors.buttonGrey,
          )

        ],
      ),
    );
  }


  void dialogConfirmDelete(BuildContext context ) {
    AppNavigationAdmin.dialogConfirmDelete(
        context: context ,
        onPressedConfirm: () => onPressedConfirmDelete()
    );
  }

}