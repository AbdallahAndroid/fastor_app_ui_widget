import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:flutter/material.dart';

class TitleAppBar extends StatelessWidget {

  String title;

  TitleAppBar( this.title);

  @override
  Widget build(BuildContext context) {
    return Container(
      child: TextApp( title,
        fontSize: Figma.h(16),
        color: Colors.white,
      ),
      width: DeviceTools.getWidth(context),
      // color: Colors.red,
    );
  }
}