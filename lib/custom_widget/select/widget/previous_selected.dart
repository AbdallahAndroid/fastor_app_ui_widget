
import 'package:fastor_app_ui_widget/custom_widget/select/dropdown_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/select/widget/dropdown_content.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:flutter/material.dart';


extension PreviousSelected on DropdownAppState {


  Widget  chooseHintWidget(){

    /**
        // if( widget.previousSelectedText == null ) {
        //   return _hint();
        // } else {
        //   return previousSelectedWidget();
        // }
        return _hint();
        }

     */
    if(widget.hintWidget != null ) return widget.hintWidget!;

    return  Container(
        height: chooseFontSize()  * 2, /// fix padding top/bottom of text not working
      child: TextApp( widget.hintText??"select",
          width: getWidthTextWidget(),
          padding:  widget.hintPadding != null ? widget.hintPadding : widget.paddingText??EdgeInsets.only(  left: 10, right: 10),
          fontSize:  chooseFontSize(),
          fontFamily: chooseFontFamily( - 1),
          color:   widget.colorHintText,
          textAlign: widget.textAlignItemDropdown ?? TextAlign.start
      ),
    );
  }


// Widget previousSelectedWidget(){
//   if( widget.previousSelectedText == null ) return SizedBox();
//   return TextApp( widget.previousSelectedText??"",
//     padding: widget.paddingText??EdgeInsets.only( left: 10, right: 10),
//     color: getColorItemTextWhenSelected( ),
//     // color:  widget.textStyleItemDropdown != null ? widget.textStyleItemDropdown!.color :  widget.colorHintText,
//     fontSize:  widget.textStyleItemDropdown != null ? widget.textStyleItemDropdown!.fontSize! : 15 ,
//     fontFamily: widget.textStyleItemDropdown != null ? widget.textStyleItemDropdown!.fontFamily : null ,
//     textAlign: widget.textAlignItemDropdown ?? TextAlign.left ,
//   );
// }

}