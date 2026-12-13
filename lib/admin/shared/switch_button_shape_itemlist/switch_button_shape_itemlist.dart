import 'package:fastor_app_ui_widget/core/network/parse/api_parser_app.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/app_decoration.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/custom_widget/switch/switch_app.dart';
import 'package:flutter/material.dart';

typedef SwitchButtonShapeItemListOnTap = void Function( bool newValue );

class SwitchButtonShapeItemList  extends StatelessWidget{

  String title;
  bool currentStatus;
  SwitchButtonShapeItemListOnTap  onTap;

  SwitchButtonShapeItemList({
    required this.title,
    required this.currentStatus,
    required this.onTap,
});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        var newValueVerseCurrentStatus = !makeBoolean(  currentStatus );
        onTap(  newValueVerseCurrentStatus );
      },
      child: Container(
        width: DeviceTools.getWidth(context),
        padding: EdgeInsets.all( AppDimension.radiusCard ),
        margin: EdgeInsets.symmetric(vertical: 4),
        decoration: AppDecoration.selectedOrUnSelectedCardAdminPanel(   currentStatus, radius: AppDimension.radiusCard),
        child: SwitchApp(
            text:  title  ,
            color_switch_active: AppColors.red,
            size_scale: 0.7 ,
            defaultValue:  makeBoolean( currentStatus ),
            onChange: ( newValue){
              onTap(  newValue );
            }
        ),
      ),
    );
  }

}