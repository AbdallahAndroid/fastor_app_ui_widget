
import 'package:fastor_app_ui_widget/custom_widget/select/dropdown_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/select/widget/previous_selected.dart';
import 'package:fastor_app_ui_widget/custom_widget/select/core/spinner_view.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:flutter/material.dart';



extension DropdownContent on DropdownAppState {


  Widget dropdown() {
    return SpinnerView(
      childers: _listItemDropDownWidget(),
      width_frame: widget.width,
      height_frame: widget.height_frame ?? DropdownApp.defaultHeight,
      radiusButton: widget.radiusButton,
      iconSize: widget.iconSize,
      menuMaxHeight: widget.menuMaxHeight,
      colorDropdownMenu: widget.colorDropdownMenu,
      colorDropdownButtonOutline: widget.colorDropdownButtonOutline,
      underlineColor: widget.underlineColor,
      iconDropdown: widget.iconDropdown,
      textStyleItemDropdown: widget.textStyleItemDropdown,
      decorationOutlineDropdown: widget.decorationOutlineDropdown,
      errorMessageBackend: widget.errorMessageBackend,
      errorBackendKeyJson: widget.errorBackendKeyJson,
      errorBackendJson: widget.errorBackendJson,
      errorTextStyle: widget.errorTextStyle,
      errorOutlineDropdownDropdown: widget.errorOutlineDropdownDropdown,
      hintWidget: chooseHintWidget(),
      previousPosition: widget.previousPosition,
      textDirection: widget.textDirection,
      onSelectPosition: (p, isRemoveSelected) {
        if (isRemoveSelected) {
          selected_name = null;
          if (widget.onRemoveSelected != null) widget.onRemoveSelected!();
          return;
        }

        //set new result
        selected_name = widget.names[p];
        selected_position = p;

        //callback
        widget.listener(selected_name!, selected_position!);
      },

    );
  }


  List<Widget> _listItemDropDownWidget() {
    List<Widget> listWidget = [];
    int position = 0;
    widget.names.forEach((name) {
      Widget w = _getItemDropdownWidget(name, position);
      listWidget.add(w);
      position += 1;
    });
    return listWidget;
  }


  Widget _getItemDropdownWidget(String name, int positionName) {
    return  Container(
      height: chooseFontSize()  * 2, /// fix padding top/bottom of text not working
      // color: Colors.blue, /// for testing
      padding: widget.paddingText ?? EdgeInsets.only(left: 10, right: 10),
      child: TextApp(name,
        color: getColorItemTextWhenSelectedOrNot(positionName),
        width: getWidthTextWidget(),
        // color:  widget.textStyleItemDropdown != null ? widget.textStyleItemDropdown!.color :  widget.colorHintText,
        fontSize: chooseFontSize(),
        fontFamily: chooseFontFamily( positionName ),
        textAlign: widget.textAlignItemDropdown ?? TextAlign.start,
      ),
    );
  }

  double getWidthTextWidget() {
    return widget.width -
        8; //set width to fix alignment, while -4 is required due to boarder;
  }


  chooseFontSize() {
    return widget.textStyleItemDropdown != null ? widget
        .textStyleItemDropdown!.fontSize ?? 15 : widget.fontSize ?? 15;
  }


  String? chooseFontFamily(int positionName){
    bool isSamePositionSelected = positionName ==  selected_position;
    if( widget.fontFamilySelected != null && isSamePositionSelected ) return widget.fontFamilySelected!;
    return widget.textStyleItemDropdown != null ? widget
        .textStyleItemDropdown!.fontFamily : widget.fontFamily;
  }
}