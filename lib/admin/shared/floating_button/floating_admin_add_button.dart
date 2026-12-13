import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';
import 'package:fastor_app_ui_widget/core/utils/boarder/boarder_helper.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class FloatingAdminAddButton extends FloatingActionButton {


  FloatingAdminAddButton({required super.onPressed });


    @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppDimension.paginateHeightFrame  + 16.h, right: AppDimension.marginAllScreen ),
      child: FloatingActionButton.small(
        onPressed: onPressed,
        backgroundColor: AppColors.white,
        // shape:
        child: Icon( Icons.add , size: 24.h , color: AppColors.primary,),
      ),
    );
  }

}