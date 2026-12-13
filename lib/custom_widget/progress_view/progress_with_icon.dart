import 'package:fastor_app_ui_widget/core/utils/boarder/boarder_helper.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';

import 'package:fastor_app_ui_widget/custom_widget/animate/rotation_horizontal_change_icon_every_one_second.dart';
import 'package:fastor_app_ui_widget/custom_widget/progress_view/progress_circle_app.dart';
import 'package:flutter/material.dart';

class ProgressWithIcon extends StatelessWidget {

  IconData icon;

  ProgressWithIcon( {
    required this.icon
});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Figma.w( 150 ),
      decoration: BoarderHelper.cardView(
          colorBackground: AppColors.progressContainer,
          radiusSize: 15
      ),
      padding: EdgeInsets.all( 20 ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon( icon, // Icons.notification_important_outlined
            color: AppColors.iconInsideProgressContainer,
            size: Figma.h( 100),
          ),
          SizedBox( height: AppDimension.marginBetweenInputFields ,),
          ProgressCircleApp(color: AppColors.progressCircle, size: Figma.h( 40),),
        ],),
    );
  }


}