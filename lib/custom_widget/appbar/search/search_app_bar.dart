
import 'package:fastor_app_ui_widget/core/utils/keyboard_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/boarder/boarder_helper.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/lang/positioned_app.dart';
import 'package:fastor_app_ui_widget/core/utils/size/notch_bar_size_helper.dart';
import 'package:fastor_app_ui_widget/custom_widget/textfield/text_field_on_complete_controller.dart';
import 'package:fastor_app_ui_widget/custom_widget/textfield/regular/text_field_app.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';


class SearchAppBar extends StatefulWidget implements PreferredSizeWidget {

  static double height = Figma.h( 70 ) ;

  BuildContext pageContext;
  String hint;
  ValueChanged<String>  onChanged;
  ValueChanged<String>  onCompleted;

  SearchAppBar( {
    required this.pageContext,
    required this.hint,
    required this.onChanged,
    required this.onCompleted
});

  @override
  State<SearchAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(height);
}

class _CustomAppBarState extends State<SearchAppBar> {

  var searchController = TextEditingController();
  var onCompleteHandler = TextFieldOnCompleteController();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.topCenter,
      padding: EdgeInsets.only(top:  NotchBarSizeHelper.getTop( widget.pageContext)),
      height:  SearchAppBar.height + NotchBarSizeHelper.getTop(context) ,
      width: DeviceTools.getWidth(context),
      child: containerAppbar()
    );
  }


  containerAppbar(){
    return Container(
      height: SearchAppBar.height,
      color: Colors.black,//AppColor.appBarBackground,
      padding: EdgeInsets.symmetric(
          horizontal: 30, //DimensionResource.marginLeftRightScreen ,
          vertical: Figma.h(10 )
      ),
      child: textFieldCard(),
    );
  }


  textFieldCard(){
    return Container(
      decoration: BoarderHelper.cardView(
          radiusSize: 15,
          colorBackground: Colors.grey.withOpacity( 0.5),//AppColor.textFieldBackground,
          colorLine: Colors.grey, //AppColor.textFieldBoarderLineBeforeFocused
      ),
      child: iconAndInputField(),
    );
  }


  Widget iconAndInputField(){
    return Stack(children: [
      Container( child: textFieldSearch(), padding: EdgeInsets.symmetric(horizontal: Figma.w(16 )),),
      PositionedApp.langApp(child: iconSearch() , left: 0 )
    ],);
  }


  Widget textFieldSearch(){
    return TextFieldApp(
      // errorMessage: isStateTypeErrorSearchText() ?  (stateCubit as StoreSearchByTextErrorState).message : null ,
      showOutlineInput: false,
      fontSize: Figma.h(14 ),
      controller: searchController,
      // fontFamily: FontResource.regular,
      hint_text: widget.hint,
      isRemoveUnderline: true,
      // hint_color: AppColor.textFieldHint,
      // text_color: AppColor.textFieldText,
      textInputAction: TextInputAction.search,
      padding: EdgeInsets.only(
          top: Figma.h( 12 ),
          left: Figma.w( 20 ),
          right: Figma.w( 20 ),
          bottom: Figma.h( 11 )
      ),
      onChanged: (s){
        widget.onChanged( searchController.text);
        onChangeHappenedOrOnSubmitButtonClicked(searchController.text);
      },
    );
  }


  Widget iconSearch(){
    return GestureDetector(
      onTap: (){
        ToolsKeyboard.dismiss(context);
        // cubit!.clickOnSearchByTextStores(   );
        widget.onChanged( searchController.text);
        onChangeHappenedOrOnSubmitButtonClicked(searchController.text);
      },
      child:  Container(
        margin: EdgeInsets.only(bottom: 10),
        color: Colors.transparent,
        padding: EdgeInsets.all( 10 ),
        child: LangApp.rotateImageOrIcon(Icon(
          CupertinoIcons.search,
          color: Colors.black, //AppColor.textFieldIcon,
          size: Figma.h(25),
        )) ,
      ),
    );
  }

  //---------------------------------------------

  onChangeHappenedOrOnSubmitButtonClicked(String s ) {
    onCompleteHandler.onChange(s,  callback: (textWritten) {
      widget.onCompleted(textWritten);
    });
  }



}