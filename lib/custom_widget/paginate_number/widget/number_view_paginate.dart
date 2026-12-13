


import 'package:fastor_app_ui_widget/custom_widget/listview/list_view_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/paginate_number/logic/number_controller.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../paginate_bar_app.dart';


extension NumberViewPaginate on PaginateBarState {

  //---------------------------------------------------------------------------- rows numbers

  Widget  rowNumbersListHorizontal(){
    initNumberListWidget();
      return ListViewApp.t(context: context, children: listNumberWidget, axis: Axis.horizontal);
  }



 }
