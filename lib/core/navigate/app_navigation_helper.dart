import 'package:fastor_app_ui_widget/core/navigate/navigation_tools.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/custom_widget/map/picker_location/picker_location_screen.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/bottom_picker_dialog/bottom_picker_dialog.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/data/data_picker_entity.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/listener/typedef_dialog_picker.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/search_bottom_picker_dialog/search_bottom_picker_dialog.dart';
import 'package:flutter/material.dart';

class AppNavigationHelper{


  ///----------------------------------------------------------------- picker dialog

  static void dialogBottomSheepPickerGeneric({
    required BuildContext context,
    required String titleDialog,
    required List<DataPickerEntity> dataEntities,
    required ListViewDialogPickerGenericListener listener,
    String? previousSelectedId
  }) {
    var dialog = BottomPickerDialog(
      titleDialog: titleDialog,
      dataEntities: dataEntities,
      previousSelectedId: previousSelectedId,
      listener: listener,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.dialogDismisableBackground,
      builder: (BuildContext context) {
        return Theme(
          data: Theme.of(context), // forces inheritance
          child: dialog,
        );
      },
    );
  }


  static void dialogPickerGenericTypeSearchBottomSheet({
    required BuildContext context,
    required String titleDialog,
    required List<DataPickerEntity> dataEntities,
    required ListViewDialogPickerGenericListener listener,
    String? previousSelectedId
  }) {
    var dialog = SearchBottomPickerDialog(
      titleDialog: titleDialog,
      dataEntities: dataEntities,
      previousSelectedId: previousSelectedId,
      listener: listener,
    );
    NavigationTools.pushTransparentAnimateFade(context, dialog);
  }

  static mapPickerScreen( {
    required BuildContext context,
    required String? lat,
    required String? lng,
    required PickerLocationOnComplete onComplete
  } ) {
    var page = PickerLocationScreen(
        dataSelectedPreviousLat: lat,
        dataSelectedPreviousLng: lng ,
        onComplete: onComplete );
    NavigationTools.pushAnimateFade(context, page);
  }

  static void profileMain(BuildContext context) {

  }

  static void notificationFromFcm(BuildContext context) {

  }

  static void notificationMainPage(BuildContext buildContext) {

  }
}