
import 'package:fastor_app_ui_widget/core/utils/boarder/border_radius_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/custom_widget/button/icon/button_icon_and_text.dart';
import 'package:fastor_app_ui_widget/custom_widget/effect/card/glass/effect_glass_background_card.dart';
import 'package:flutter/material.dart';

class ButtonEffectGlassIconAndText extends StatelessWidget {


  double width;
  double height;

  String text;
  Widget image;
  GestureTapCallback onTap;

  ButtonEffectGlassIconAndText({
    required this.width,
    required this.height,
    required this.text,
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return  EffectGlassBackgroundCard(
        width:  width  ,
        height:  height ,
        radiusBorder: BorderRadiusTools.get( radius_all: 16.r )
        , child: ButtonIconAndText(
            colorBackground: Colors.transparent,
            width: DeviceTools.getWidth(context) ,
            text: text ,
            image: image ,
            onTap:  onTap
    )
    );
  }
}