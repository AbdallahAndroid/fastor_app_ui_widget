import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/custom_widget/toast/tools_toast.dart';
import 'package:flutter/material.dart';
import 'package:fastor_app_ui_widget/custom_widget/button/button_cutom/button_full_transparent.dart';
import 'package:fastor_app_ui_widget/custom_widget/button/button_cutom/button_primary.dart';
import 'package:fastor_app_ui_widget/custom_widget/button/button_cutom/button_semi_transparent.dart';
import 'package:fastor_app_ui_widget/custom_widget/column/column_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/bottom_picker_dialog/logic/bottom_picker_controller.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/bottom_picker_dialog/widget/item_selected_or_un_selected_shape.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/data/data_picker_entity.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/listener/typedef_dialog_picker.dart';
import 'package:fastor_app_ui_widget/custom_widget/picker/listview_picker/widget/list_item_picker.dart';

import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';



enum BottomPickerShapeEnum {  confirmBottom, oneClick}

class BottomPickerDialog extends StatefulWidget {

  double? heightListviewFixed ; //

  BottomPickerShapeEnum? bottomPickerShape;

  String? previousSelectedId;
  DataPickerEntity? previousSelectedEntity;
  String titleDialog;
  List<DataPickerEntity> dataEntities;
  ListViewDialogPickerGenericListener listener;


  BottomPickerDialog({
    required this.titleDialog,
    required this.dataEntities,
    required this.listener,
    this.previousSelectedId,
    this.bottomPickerShape
  }){
    bottomPickerShape ??= BottomPickerShapeEnum.confirmBottom;
    setDefaultHeightFixedIfNeeded();
    setPreviousSelectedIfFound();
  }

  setDefaultHeightFixedIfNeeded(){
    if( dataEntities.length > 6) {
      heightListviewFixed  = Figma.h( 275 );
    }
  }


  void setPreviousSelectedIfFound() {
    if(  previousSelectedId == null ) return;
    for( var entity in  dataEntities ) {
      if (entity.id ==  previousSelectedId || entity.title ==  previousSelectedId ) {
        previousSelectedEntity = entity;
        break;
      }
    }
  }


  @override
  BottomPickerDialogState createState()  => BottomPickerDialogState( previousSelectedEntity);
}

class BottomPickerDialogState extends State<BottomPickerDialog> {

  //---------------------------------------------------------------- variable


  int indexListview = 0;
  DataPickerEntity? selectedEntity;

  BottomPickerDialogState(DataPickerEntity? previousSelectedEntity){
    selectedEntity =  previousSelectedEntity;
  }


  //---------------------------------------------------------------- ui

  @override
  Widget build(BuildContext context) {
    return Container(
      width:  DeviceTools.getWidth(context), //MediaQuery.of(context).size.width,
      decoration: cardViewTopRadiusOnly(),
      child: contentUICard(),
    );
  }

  //---------------------------------------------------------------- card ui

  BoxDecoration cardViewTopRadiusOnly(   ) {
    //set default
    var radiusSize = 15.0;

    // radius
    var radiusBorder = BorderRadius.only(
      topLeft: Radius.circular(radiusSize ),
      topRight: Radius.circular(radiusSize ),
    );

    return BoxDecoration(
        border: Border.all(color: Colors.grey.withOpacity(0.3) , width:  1) ,
        borderRadius: radiusBorder ,
        color:  AppColors.textFieldBackground//Colors.white                                                          //background color
    );
  }


  Widget contentUICard(){
    return ColumnApp(
      children: [
        titleDialog(),
        listViewItems(),
        if( widget.bottomPickerShape! == BottomPickerShapeEnum.confirmBottom ) buttonChoose(),
        if( widget.bottomPickerShape! == BottomPickerShapeEnum.confirmBottom ) SizedBox(height: Figma.h(10),),
        if( widget.bottomPickerShape! == BottomPickerShapeEnum.confirmBottom ) buttonCancel(),
        SizedBox(height: Figma.h(10),),
      ],
    );
  }


  Widget titleDialog(){
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      width: MediaQuery.of(context).size.width,
      alignment: LangApp.isArabic? Alignment.topRight : Alignment.topLeft, // LangApp.getAlignmentGeometryStart(),
      child:  Text( widget.titleDialog,
        style: TextStyle(
            color: AppColors.textPrimary,
            // fontFamily: FontResources.mediumPoppins,
            fontSize: Figma.h(16)
        ),
      ),
    );
  }

  //--------------------------------------------------------------- list view

  Widget listViewItems( ) {
    indexListview = 0;
    return Expanded(child: ListView.separated(
        separatorBuilder: ( ctx, index ) => SizedBox( height: 8.h ,),
        // primary: true,
        // shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: widget.dataEntities.length,
        itemBuilder: (ctx, index )   {
          var entity = widget.dataEntities[index];
          updateValueOfEntityWhileLoadingBuilder(entity);
          return itemPicker( entity);
        })
    );

    // var listView =  ListView.builder(
    //     primary: true,
    //     shrinkWrap: true,
    //     itemCount: widget.dataEntities.length,
    //     itemBuilder: (ctx, index )   {
    //       var entity = widget.dataEntities[index];
    //       updateValueOfEntityWhileLoadingBuilder(entity);
    //       return itemPicker( entity);
    //     });
    // return SizedBox(
    //   height: widget.heightListviewFixed,
    //   child: listView  ,
    // );
  }

  Widget itemPicker(DataPickerEntity entity) {
    return     ItemSelectedOrUnSelectedShape(
      entity: entity,
      isHideImage: true ,
      listener: (DataPickerEntity entity ){
        //print("BottomPickerDialog - click - entity: $entity");
        setState(() {
          selectedEntity = entity;
          inCaseShapeOneSingleClickAutoDismissDialog();
        });
      },
    );
  }

  Widget buttonChoose(){
    return ButtonPrimary( "Choose".tra(), () {
      if(selectedEntity == null ) {
        ToolsToast.bottom(context,  "choose one item".tra() );
        return;
      }
      successSelectAndDismissDialog();
    },
      radius: 0,
      height: Figma.h(43),
      fontSize: Figma.h(16),
    );
  }


  Widget buttonCancel(){
    return ButtonFullTransparent(
      "Cancel".tra(),
          (){
        Navigator.pop(context);
      },
      width: MediaQuery.of(context).size.width,
      radius: 0,
      height: Figma.h(43),
      fontSize: Figma.h(16),
    ) ;
  }


}