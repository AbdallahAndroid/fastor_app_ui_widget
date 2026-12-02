import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/custom_widget/scaffold/scaffold_app.dart';
import 'package:flutter/material.dart';

import 'package:qr_flutter/qr_flutter.dart';

class DialogQrcodePreview extends StatelessWidget {


  String value;

  DialogQrcodePreview( this.value );

  @override
  Widget build(BuildContext context) {
    return ScaffoldApp(
      shapeTransparent: true,
      body:  Container(
        width: DeviceTools.getWidth(context),
        height: DeviceTools.getHeight(context),
        child: qr(),
        alignment: Alignment.center,
      ),
    );

  }

  qr() {
    return  QrImageView(
      data: value,
      version: QrVersions.auto,
      size: 180.wr,
      padding: EdgeInsets.all( 15.wr ),
      foregroundColor: AppColors.white,
      backgroundColor: AppColors.black,
    );
  }

}