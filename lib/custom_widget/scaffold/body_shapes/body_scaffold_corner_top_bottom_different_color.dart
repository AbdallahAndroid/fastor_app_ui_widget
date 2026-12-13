
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';
import 'package:fastor_app_ui_widget/core/utils/boarder/border_radius_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:flutter/material.dart';

class BodyScaffoldCornerTopBottomDifferentColor extends StatelessWidget {

  Widget body;

  BodyScaffoldCornerTopBottomDifferentColor( { required this.body });


  @override
  Widget build(BuildContext context) {
      return Container(
        width: DeviceTools.getWidth(context),
        color: AppColors.primary,
        child: ClipRRect(
            borderRadius: BorderRadiusTools.top( radius: AppDimension.radiusAllScreen ),
            child: Container(
              color: AppColors.colorBackgroundNavigation,
              child: ClipRRect(
                borderRadius: BorderRadiusTools.bottom( radius: AppDimension.radiusAllScreen ),
                child: body ,
              ),
            )
        ),
      );
  }
}