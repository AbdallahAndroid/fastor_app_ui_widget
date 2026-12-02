import 'package:fastor_app_ui_widget/core/resource/font_project.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/core/tablet_phone_size.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:flutter/material.dart';

class AdminTextHeader extends StatelessWidget {

  String text;

  AdminTextHeader( this.text );

  @override
  Widget build(BuildContext context) {
    return TextApp( text  ,
      fontFamily: FontProject.w900,
      fontSize: 20.spt ,
    );
  }
}