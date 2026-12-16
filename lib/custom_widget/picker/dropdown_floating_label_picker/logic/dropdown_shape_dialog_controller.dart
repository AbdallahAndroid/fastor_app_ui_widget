import 'package:fastor_app_ui_widget/core/navigate/app_navigation_helper.dart';

import 'package:fastor_app_ui_widget/custom_widget/picker/data/data_picker_entity.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/data/data_picker_mapper.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/dropdown_floating_label_picker/dropdown_floating_label_with_entity_all_picker.dart';

import 'package:fastor_app_ui_widget/custom_widget/toast/tools_toast.dart';


import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:flutter/material.dart';

extension DropdownShapeDialogController on DropdownFloatingLabelWithEntityAllPicker {

  void validaBeforeOpenDialogPicker(BuildContext context ) {

    /// case no items
    if(  dataEntities == null ||  dataEntities!.isEmpty ) {
      ToolsToast.bottom(context,  "No Items Found".tra() );
      return;
    }

    /// case only one item ( entityAll )
    if(  dataEntities!.length  == 0 ) {
      ToolsToast.bottom(context,  "No Items Found".tra() );
      return;
    }

    AppNavigationHelper.dialogBottomSheepPickerGeneric(
        context: context,
        titleDialog:  title,
        dataEntities:  dataEntities as List<DataPickerEntity>,
        previousSelectedId: dataSelectedPrevious?.id??DataPickerMapper.getEntityAll().id,
        listener: ( DataPickerEntity selected ) {



          /// update by type "entity all" or any other entity
          if( entityAll != null ) {
            if( DataPickerMapper.isEntityAll(selected) ) {
              this.dataSelectedPrevious = null ;
              if(onSelectAll!= null ){
                onSelectAll!( );
              } else {
                _defaultUpdateSelected(selected);
              }
            } else {
              _defaultUpdateSelected(selected);
            }
          }  else {
            _defaultUpdateSelected(selected);
          }

        }
    );
  }


  void _defaultUpdateSelected(DataPickerEntity selected) {
    this.dataSelectedPrevious = selected;
    onSelectEntity(selected);
  }


  String? returnEntityAllIdInCaseTypeFoundEntityAll() {
    if( entityAll != null ) {
      return DataPickerMapper.getEntityAll().id;
    } else {
      return null;
    }
  }




}