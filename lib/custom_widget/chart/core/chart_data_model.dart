
import 'package:fastor_app_ui_widget/custom_widget/chart/core/chart_data_entity.dart';

class ChartDataModel extends ChartDataEntity {

  ChartDataModel(super.pointX, super.pointY);

  @override
  String toString() {
    return 'ChartDataModel{pointX: $pointX, pointY: $pointY}';
  }



}