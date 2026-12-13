import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/core/chart_data_entity.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/core/chart_data_model.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/core/chat_data_calculator.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/core/enum_shape_price.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/price_widget/logic/chart_price_controller.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/price_widget/widget/axis_chart_price.dart';
import 'package:fastor_app_ui_widget/custom_widget/progress_view/progress_circle_app.dart';
import 'package:flutter/material.dart';

import 'package:syncfusion_flutter_charts/charts.dart';

class ChartPriceProduct extends StatefulWidget {

  double width;

  List<ChartDataModel> data  ;
  EnumChartPriceShape shape;

  ChartPriceProduct( {
    required this.width,
    required this.data,
    required this.shape,
  })  {

    setDefaultValues();
  }


  setDefaultValues(){
    if( width < 30 ) { width = 30; }
  }


  @override
  ChartPriceProductState createState() => ChartPriceProductState();

}
class  ChartPriceProductState extends State<ChartPriceProduct> {

  bool showWidget = false;


  @override
  void initState() {
    super.initState();
     waitAndShowWidget();
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ,
      height: getHeightFixedOrNotByChooseShapeOfChart(),
      padding: EdgeInsets.only(
        right: Figma.w( isDetailShape() ?  5 : 0  )  ,
      ),
      child: showWidget ? chartContentUI() : placeholderLoading(),
    );
  }


  double? getHeightFixedOrNotByChooseShapeOfChart(){
    if( isDetailShape() ) return null;
    if( isSmallShape() ) return  widget.width * 1 ;
    return null;
  }

  Widget placeholderLoading(){
    return Container(
      width: widget.width,
      height:  isDetailShape() ? Figma.h( 310 ) : null   ,
      child: isDetailShape() ? ProgressCircleApp( color: AppColors.textPrimary, size: 40, ) : null ,
    );
  }


  Widget chartContentUI() {
    return  SfCartesianChart(

        /// color indicator line
        palette:   <Color>[
          chooseColorVoteUpOrDown(),
      ],

      /// line right and top
      plotAreaBorderColor: colorBoarderLineOutlineChart(),
      plotAreaBorderWidth: getWidthBoarderLineOutlineChart(),

      primaryXAxis: axisX(),
      primaryYAxis:  axisY(),
      series: <LineSeries<ChartDataEntity, double>>[
        LineSeries<ChartDataEntity, double>(
          dataSource: widget.data,
          xValueMapper: (ChartDataEntity data, _) => data.pointX,
          yValueMapper: (ChartDataEntity data, _) => data.pointY,
        )
      ],
    );
  }


  Color colorBoarderLineOutlineChart(){return AppColors.textSecondary;}

  double getWidthBoarderLineOutlineChart(){
    if( isDetailShape() ) {
      return 0.5 ;
    } else {
      return 0;
    }
  }

  double getWidthLineIndicatorChart(){
    if( isDetailShape() ) {
      return 0.5 ;
    } else {
      return 0;
    }
  }



  Color chooseColorVoteUpOrDown(){
    if( ChatDataCalculator.isVoteUp( widget.data)  ) {
      return  AppColors.greenDark;
    } else {
      return AppColors.red;
    }
  }


}

