
import 'package:fastor_app_ui_widget/core/utils/boarder/boarder_helper.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';

import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/paginate_number/paginate_bar_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/paginate_number/logic/number_controller.dart';
import 'package:flutter/material.dart';

extension BoxNumberItem on PaginateBarState {


  //----------------------------------------------------------------------- build

  Widget boxNumberItem({
    required int page ,
    required bool isSelected}){

    var textWidget =  TextApp( "" + page.toString()  ,
        color: Colors.black,
        padding: EdgeInsets.symmetric( horizontal: 20 , vertical: 6),
        margin: EdgeInsets.only( right: 20 ),
        height: 25,
        fontSize: 15,
        decoration: isSelected? decoration_selected() : decoration_unselected()
    );

    return setupClickOnThisNumber( page, isSelected, textWidget);
    // return textWidget;
  }


  BoxDecoration decoration_selected() {
    return BoarderHelper.rounded(
        radiusSize: 20 ,
        colorBackground: Colors.grey // colorBackground: DSColor.tap_active
    );
  }


  BoxDecoration decoration_unselected() {
    return BoarderHelper.rounded( radiusSize: 20 ,
        colorBackground:  Colors.green );
  }

  //------------------------------------------------------------------------- click on number

  Widget setupClickOnThisNumber(int page, bool isSelected, Widget textWidget) {

    return GestureDetector( child : textWidget, onTap:  (){
      Log.i( "setupClickOnThisNumber() - Click scaffold: " + page.toString()  );

      msgError = null;

      // //update selected
      widget.currentPage = page;

      //redraw list numbers
      initNumberListWidget();

      setState(() {

      });

      //interface
      widget.paginateNumberChange(page);
    } );
  }

}