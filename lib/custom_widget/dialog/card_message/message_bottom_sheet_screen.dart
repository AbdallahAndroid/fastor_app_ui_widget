import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';
import 'package:fastor_app_ui_widget/core/resource/font_project.dart';
import 'package:fastor_app_ui_widget/core/utils/boarder/boarder_helper.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';

import 'package:fastor_app_ui_widget/custom_widget/button/button_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:flutter/material.dart';

/// example to use :
///
///          if(  cubit!.state is CityErrorState ) MessageCardCenterScreen(
//               msg:  "Failed Download Cities".tra(),
//             onPressedOk: () => cubit!.downloadAllCitiesAndSettingMapValidateNotDownloadedYet()
//         ),
///
class MessageBottomSheetScreen extends StatelessWidget {

  String msg;
  String? titleOk;
  String? titleCancel;
  Color? backgroundColor;
  VoidCallback? onPressedOk;
  VoidCallback? onPressedCancel;

  MessageBottomSheetScreen( {
    required this.msg,
    required this.onPressedOk,
    this.backgroundColor,
    this.onPressedCancel,
    this.titleOk,
    this.titleCancel
  });


  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.bottomCenter,
      child: Stack(
        children: [

          /// around area to dismiss
          GestureDetector(
            onTap: () {
              if(onPressedOk != null ) onPressedOk!();
              if(onPressedOk == null ) Navigator.pop(context);
            },
            child: Container(
              width: DeviceTools.getWidth(context),
              height: DeviceTools.getHeight(context),
              color: backgroundColor??AppColors.backgroundDialogDismissCaseHaveMessageTypeEffectGlass ,
            ),
          ),


          Positioned(child:  cardMessage(context), bottom: 0 ,),
        ],
      ),
    );
  }

  cardMessage(BuildContext context ) {
    return Container(
      decoration: BoarderHelper.cardView(
        colorBackground: AppColors.backgroundDialog,
        radiusBorder: AppDimension.radiusDialogBottomSheet(),
        colorLine: AppColors.dialogDismisableBackground
      ),
      width: DeviceTools.getWidth(context),
      // margin:  EdgeInsets.all( 15.w ),
      padding: EdgeInsets.all( 24.h ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox( height: 8.h,),

          TextApp( msg, fontSize: 18.sp, fontFamily: FontProject.w700, ),
          SizedBox( height: 32.h ,),

          /// shape buttons
          if(onPressedCancel != null ) shapeTwoButtonOkAndCancel(context),
          if(onPressedCancel == null ) shapeButtonOk (context),
          SizedBox( height: 32.h ,),

        ],
      ),
    );
  }

  shapeTwoButtonOkAndCancel(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [

        /// ok
        ButtonApp( titleOk??"OK".tr(),   (){

          if(onPressedOk != null ) onPressedOk!();
          if(onPressedOk == null ) Navigator.pop(context);
        } ,
          width: 100.w ,
          height: 52.hr,
        ),

        // cancel
        if(onPressedCancel != null || titleCancel != null )ButtonApp( titleCancel??"Cancel".tr(),   (){

          if(onPressedCancel != null ) onPressedCancel!();
        } ,
          width: 100.w ,
          height: 52.hr ,
          background: AppColors.greyLight,
        ),

      ],
    );
  }


  shapeButtonOk(BuildContext context ){
    return ButtonApp( titleOk??"OK".tr(),   (){

      if(onPressedOk != null ) onPressedOk!();
      if(onPressedOk == null ) Navigator.pop(context);
      } ,

        width: AppDimension.dialogWidth() ,
        height: 52.hr,
      );
  }



}