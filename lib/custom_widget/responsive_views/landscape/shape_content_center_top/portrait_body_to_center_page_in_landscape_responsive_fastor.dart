
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/custom_widget/responsive_views/helper/responsive_app_constant.dart';
import 'package:flutter/material.dart';

class PortraitBodyToCenterPageInLandscapeResponsiveApp extends StatelessWidget {

  Widget body ;

  PortraitBodyToCenterPageInLandscapeResponsiveApp( { required this.body });

  @override
  Widget build(BuildContext context) {
    var boxTheChild =  Container(
     width: DeviceTools.isLandscape(context)?ResponsiveAppConstant.widthChangeInCaseLandscape : null ,
      child: body,
      alignment: DeviceTools.isLandscape(context)?Alignment.center : null,
    );

    return Container(
      width: DeviceTools.getWidth(context),
      alignment: Alignment.center,
      child: boxTheChild,
    );
  }
}