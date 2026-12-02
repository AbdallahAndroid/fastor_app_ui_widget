
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';
import 'package:fastor_app_ui_widget/custom_widget/progress_view/progress_circle_app.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProgressDownloadWhileScrolling extends StatelessWidget {


  @override
  Widget build(BuildContext context) {
    return Container(
      width: DeviceTools.getWidth(context),
      padding: EdgeInsets.all( AppDimension.marginAllScreen),
      alignment: Alignment.center,
      child: ProgressCircleApp( color: Colors.orange, size: 40,),
    );
  }



}