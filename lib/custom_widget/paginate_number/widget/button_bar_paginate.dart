

import 'package:fastor_app_ui_widget/custom_widget/button/button_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/row/row_utils.dart';
import 'package:fastor_app_ui_widget/custom_widget/paginate_number/paginate_bar_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/paginate_number/logic/button_next_previous_controller.dart';
import 'package:fastor_app_ui_widget/custom_widget/paginate_number/widget/number_view_paginate.dart';
import 'package:flutter/material.dart';


extension ButtonBarPaginate on PaginateBarState {


  Widget buttonBarPaginate() {
    return Container(
        child: _buttonPrevousAndNumbersPagesListAndButtonNext(),
        alignment: Alignment.center,
      margin: EdgeInsets.only( left: 10 )
    );
  }


  Widget _buttonPrevousAndNumbersPagesListAndButtonNext(){
    return RowUtils.wrapChildren_gravityCenter( [
        _btPrevious(),
        rowNumbersListHorizontal(),
      _btNext()
    ]  );
  }

  //---------------------------------------------------------------------------- next and previouis

  Widget _btPrevious(){
    return ButtonApp( "Previous" , () {

      previousButtonFunction();
    } ,
      background: widget.colorSecondary,
      textColor: widget.colorPrimary,
        margin: EdgeInsets.only( right: 20)
    );
  }


  Widget _btNext(){
    return ButtonApp( "Next"  , () {
      nextButtonFunction();
    } ,
      background: widget.colorSecondary,
      textColor: widget.colorPrimary,
    );
  }


}