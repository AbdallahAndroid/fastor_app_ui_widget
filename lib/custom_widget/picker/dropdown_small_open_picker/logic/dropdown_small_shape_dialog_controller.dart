import 'package:fastor_app_ui_widget/custom_widget/picker/bottom_picker_dialog/bottom_picker_dialog.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/listener/typedef_dialog_picker.dart';
import 'package:fastor_app_ui_widget/custom_widget/toast/tools_toast.dart';
import 'package:flutter/material.dart';

import 'package:fastor_app_ui_widget/custom_widget/picker/dropdown_small_open_picker/dropdown_small_type_dialog_picker.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/data/data_picker_entity.dart';

import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';

extension DropdownSmallShapeDialogController on DropdownSmallTypeDialogState {

  void validaBeforeOpenDialogPicker() {

    if( widget.dataEntities == null || widget.dataEntities!.isEmpty ) {
      ToolsToast.bottom(context,  "No Items Found".tra() );
      return;
    }

    dialogBottomSheepPickerGeneric(
        context: context,
        titleDialog: widget.hint,
        dataEntities: widget.dataEntities as List<DataPickerEntity>,
        listener: ( DataPickerEntity selected ) {
          setState(() {
            this.dataSelected = selected;
            widget.listener(selected);
          });

        }
    );
  }

  static void dialogBottomSheepPickerGeneric({
    required BuildContext context,
    required String titleDialog,
    required List<DataPickerEntity> dataEntities,
    required ListViewDialogPickerGenericListener listener,
  }) {
    var dialog = BottomPickerDialog(
      titleDialog: titleDialog,
      dataEntities: dataEntities,
      listener: listener,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.1),
      builder: (BuildContext context) {
        return dialog;
      },
    );
  }


}