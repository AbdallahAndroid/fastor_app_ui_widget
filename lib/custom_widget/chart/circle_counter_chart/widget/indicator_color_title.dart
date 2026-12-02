import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';

import 'package:fastor_app_ui_widget/custom_widget/text/text_custom/text_custom_semi_bold.dart';
import 'package:flutter/material.dart';

class IndicatorColorTitle extends StatelessWidget {

  Color color;
  String title;

  IndicatorColorTitle({
    required this.color,
    required this.title
});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppDimension.marginBetweenSectionsInsideCard),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox( width: Figma.w( 10),),

          /// color
          Container(
            width: Figma.h( 16),
            height: Figma.h( 12),
            color: color,
          ),
          SizedBox( width: Figma.w( 10),),

          /// title
          TextCustomSemiBold( title.trim(), fontSize: Figma.h( 16 ), )
        ],
      ),
    );
  }
}