import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:flutter/material.dart';
import 'package:fastor_app_ui_widget/custom_widget/image/image_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/data/data_picker_entity.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/listener/typedef_dialog_picker.dart';
import 'package:fastor_app_ui_widget/custom_widget/row/row_scroll_app.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/core/utils/values/tools_validation.dart';

class ListItemPicker extends StatelessWidget {
  BuildContext? context;
  DataPickerEntity entity;
  ListViewDialogPickerGenericListener listener;
  bool isHideImage;
  bool isFirstIndex;

  ListItemPicker(
      {required this.entity,
      required this.listener,
      required this.isFirstIndex,
      required this.isHideImage});

  @override
  Widget build(BuildContext context) {
    this.context = context;

    return GestureDetector(
      child: Directionality(
        textDirection: LangApp.getTextDirection(),
        child: itemContent(),
      ),
      onTap: () {
        listener(entity);
      },
    );
  }

  Widget itemContent() {
    return Container(
      width: DeviceTools.getWidth(context!),
      height: Figma.w(40),
      padding: EdgeInsets.only(top: Figma.h(isFirstIndex ? 12 : 8)),
      alignment: LangApp.getAlignmentGeometryStart(),
      color: Colors.transparent,
      child: RowScrollApp(
        children: [
          if (isVisibleImage()) icon(),
          if (isVisibleImage())
            SizedBox(
              width: Figma.w(8),
            ),
          title()
        ],
      ),
    );
  }

  icon() {
    // Log.i("icon() - entity.imageUrl: ${entity.imageUrl}");
    return ImageApp(
      context: context!,
      width: Figma.w(33),
      height: Figma.w(21),
      colorBackground: Colors.grey.withOpacity(0.5),
      urlBackground: entity.image,
    );
  }

  title() {
    return TextApp(
      entity.title ?? "",
      fontSize: Figma.w(13),
      color: Colors.black,
    );
  }

  bool isVisibleImage() {
    // Log.i("isFoundImageData() - entity.imageUrl: ${entity.imageUrl}");
    if (isHideImage) {
      return false;
    }
    return ToolsValidation.isValid(entity.image);
  }
}
