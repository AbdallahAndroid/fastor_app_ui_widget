
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/core/chat_data_calculator.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/price_widget/chart_price_product.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/price_widget/logic/chart_price_controller.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

extension AxisChartPrice on ChartPriceProductState {


  axisX() {
    // Log.i("axisX() - length: ${widget.data.length.toDouble()}");
    return  NumericAxis(
        title:  isDetailShape() ? monthTitle() :  defaultTitle(),
        interval: 1,
        isInversed: LangApp.isArabic,
        maximum:   widget.data.length.toDouble(),
        maximumLabels:  widget.data.length ,
        majorTickLines: MajorTickLines( color: Colors.transparent, width: 0),
        minorTickLines: MinorTickLines(color: Colors.transparent, width: 0),
        minorGridLines: MinorGridLines( color: Colors.transparent, width: 0 ),

        /// color grid vertical line
        majorGridLines: MajorGridLines( color: Colors.transparent, width: 0 ),

        /// line above label
        axisLine: AxisLine( color: colorBoarderLineOutlineChart(), width: getWidthBoarderLineOutlineChart() ),
        labelStyle: TextStyle(
            color: AppColors.textPrimary,
            // fontFamily: FontResources.regular,
            fontSize: isDetailShape() ?  Figma.w( 12 ) : 0
        )
    );
  }


  axisY() {
    return NumericAxis(
        // isInversed: LangApp.isArabic,
        minimum: ChatDataCalculator.getMinimumValuePointY( widget.data ),
        maximum: maximueValueShowToRightYAxis(),
        majorTickLines: MajorTickLines( color: Colors.transparent, width: 0),
        minorTickLines: MinorTickLines(color: Colors.transparent, width: 0),
        minorGridLines: MinorGridLines( color: Colors.transparent, width: 0 ),

        /// color grid horizontal line
        majorGridLines: MajorGridLines( color: Colors.black, width: getWidthLineIndicatorChart() ),

        /// line left of value
        axisLine: AxisLine( color: colorBoarderLineOutlineChart(), width: getWidthBoarderLineOutlineChart() ),

        labelStyle: TextStyle(
            color: AppColors.textPrimary,
            // fontFamily: FontResources.regular,
            fontSize: isDetailShape() ?  Figma.w( 12 ) : 0
        )
    );
  }

  double maximueValueShowToRightYAxis() {
    double maxValue = ChatDataCalculator.getMaximumValuePointY( widget.data );
    double stepUnitValue = ChatDataCalculator.getStepOfPointY( widget .data );
    return maxValue + stepUnitValue;
  }

  AxisTitle monthTitle() {
    return  AxisTitle(
        text: "Months".tra(),
        textStyle: TextStyle(
            color: Colors.black,
            fontSize: Figma.h( 14 ),
          // fontFamily: FontResources.semiBold
        )
    );
  }


  AxisTitle defaultTitle() {
    return  AxisTitle(
        text: "Axis X".tra(),
        textStyle: TextStyle(
          color: Colors.black,
          fontSize: Figma.h( 14 ),
          // fontFamily: FontResources.semiBold
        )
    );
  }



}