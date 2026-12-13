import 'package:fastor_app_ui_widget/core/resource/font_project.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:flutter/material.dart';

class TitleDialog extends StatelessWidget {

  String title;

  TitleDialog( this.title );

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment:  Alignment.topCenter,
      child:  TextApp(  title ,
        fontSize: Figma.h(18),
        fontFamily: FontProject.w700,
        textAlign: TextAlign.center,
      ),
    );
  }
}