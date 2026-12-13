import 'package:fastor_app_ui_widget/core/utils/boarder/boarder_helper.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';

import 'package:fastor_app_ui_widget/custom_widget/animate/rotation_horizontal_change_icon_every_one_second.dart';
import 'package:fastor_app_ui_widget/custom_widget/animate/rotation_horizontal_change_icon_when_rotate_complete.dart';
import 'package:fastor_app_ui_widget/custom_widget/progress_view/progress_circle_app.dart';
import 'package:flutter/material.dart';

class ProgressAnimation extends StatelessWidget {

  IconData icon1;
  IconData icon2;

  ProgressAnimation( {
    required this.icon1,
    required this.icon2
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Figma.w( 150 ),
      height: Figma.w( 150 ),
      decoration: BoarderHelper.cardView(
          colorBackground: AppColors.progressContainer,
          radiusSize: 15
      ),
      alignment: Alignment.center,
      child:  RotationHorizontalChangeIconWhenRotateComplete(
        icon1: icon1,
        icon2: icon2,
        secondToFinish: 5,
        counterRotation: 7,
      ),
    );
  }


}