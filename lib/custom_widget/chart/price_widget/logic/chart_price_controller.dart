import 'package:fastor_app_ui_widget/custom_widget/chart/core/enum_shape_price.dart';
import 'package:fastor_app_ui_widget/custom_widget/chart/price_widget/chart_price_product.dart';

extension ChartPriceController on ChartPriceProductState {


  //------------------------------------------------------------- progress shape

  void  waitAndShowWidget() async {
    await Future.delayed(Duration(milliseconds: 300));
    setState(() {
       showWidget = true;
    });
  }

  //------------------------------------------------------------- shape methods

  bool isDetailShape(){ return EnumChartPriceShape.detail == widget.shape; }


  bool isSmallShape(){ return EnumChartPriceShape.smallIndicator == widget.shape; }



}