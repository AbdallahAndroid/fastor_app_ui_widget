
import 'package:fastor_app_ui_widget/core/utils/values/tools_number.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/circle_counter_chart/circle_counter_chart.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/circle_counter_chart/logic/request_mapper_to_pio_chart.dart';
import 'package:fl_chart/fl_chart.dart';

extension MapperPieData on CircleCounterChartState {



  /**
      PieChartSectionData(
      color: Colors.blue,
      value: 40,
      title: '40%',
      radius: 40,
      titleStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
      )
   */

  PieChartSectionData mapMetaDataIntoObjectPieChartSectionData(RequestMapperToPioChart request) {
    return PieChartSectionData(
      color: request.color,
      value: request.value,
      title: chooseTitleInChartResponsive(request.title!, request.value!),
      titleStyle: widget.textStyle,
      radius: calculateRadiusResponsive(request.value!)
      // radius: 100
    );
  }


  double calculateRadiusResponsive( double requestValue ){
    // if( requestValue < 30 ) {
    //   return 100 - requestValue;
    // }
    // if( requestValue > 80 ) {
    //   return requestValue - 30;
    // }
    // return 80;
    return 80;
  }


  String chooseTitleInChartResponsive(String requestTitle , double requestValue){
    String valuePrint = ToolsNumber.roundToPlus1( requestValue).toString();
    if( widget.valuePrefix != null ) {
      valuePrint += "\n${widget.valuePrefix}";
    }
    return valuePrint;
    // if( requestValue < 30 ) {
    //   return  valueRound1;
    // }
    //
    // return requestTitle + "\n" + valueRound1;
  }

}