
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/custom_widget/column/column_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/row/row_utils.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/textfield/validator/validator_app.dart';
import 'package:flutter/material.dart';
import 'core/extenstion_text_fields_otp.dart';

class OTPTextFieldApp extends StatefulWidget {

  int countNumber;

  //listener
  ValueChanged<String> onChangeCode;
  ValueChanged<bool> onComplete;

  //size
  double? widthOTP  ;
  double? heightByPadding  ;
  double? marginBetweenOtpField ;
  EdgeInsets? padding ;

  //color
  Color  colorText;
  Color? colorHint;
  String? fontFamily;
  double? fontSize;
  InputDecoration? decoration;
  Decoration? decorationBackground; //at the Container

  OTPTextFieldApp( {
    required this.countNumber,
    required this.colorText,
    required ValueChanged<String> this.onChangeCode,
    required ValueChanged<bool> this.onComplete,
    this.widthOTP,
    this.heightByPadding,
    this.marginBetweenOtpField,
    this.padding,

    // this.colorHint,
    this.fontFamily,
    this.fontSize,
    this.decoration, ///InputDecoration
    this.decorationBackground
  }) {
    widthOTP ??= 40;
    heightByPadding ??= 9;
    marginBetweenOtpField ??= 5;

    colorHint = colorText;

    setDefaultInputDecoration();
  }

  @override
  OTPState createState() {
    return OTPState( );
  }

  void setDefaultInputDecoration() {
    if( decoration != null ) return;
    decoration = InputDecoration(
      // contentPadding:   EdgeInsets.only(bottom: 10.h ),

      // Customize underline when not focused
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(
          color: colorText,
          width: 2, // 👈 underline width
        ),
      ),

      // Customize underline when focused
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(
          color: colorText,
          width: 2, // 👈 thicker when focused
        ),
      ),
    );
  }

}

class  OTPState extends State<OTPTextFieldApp> {


  //fields data
  var tf1_txt = "";
  var tf1_valid = AutovalidateMode.disabled;
  FocusNode tf1_node  = FocusNode();

  var tf2_txt = "";
  var tf2_valid = AutovalidateMode.disabled;
  FocusNode tf2_node  = FocusNode();

  var tf3_txt = "";
  var tf3_valid = AutovalidateMode.disabled;
  FocusNode tf3_node  = FocusNode();

  var tf4_txt = "";
  var tf4_valid = AutovalidateMode.disabled;
  FocusNode tf4_node  = FocusNode();

  var tf5_txt = "";
  var tf5_valid = AutovalidateMode.disabled;
  FocusNode tf5_node  = FocusNode();

  var tf6_txt = "";
  var tf6_valid = AutovalidateMode.disabled;
  FocusNode tf6_node  = FocusNode();

  //--------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return forceEnglishDirection();
  }


  Widget forceEnglishDirection() {
    return   Directionality(
      textDirection:   TextDirection.ltr,
      child: rowField(),
    );
  }


  Widget rowField(){
    var row  =  RowUtils.scroll( context,   [
      Container(
        decoration: widget.decorationBackground,
        margin: EdgeInsets.only( right: widget.marginBetweenOtpField!),
        padding: widget.padding??EdgeInsets.only(bottom:  10 ),
        child: tf_1(),
      ),
      Container(
        decoration: widget.decorationBackground,
        margin: EdgeInsets.only( right: widget.marginBetweenOtpField!),
        padding: widget.padding??EdgeInsets.only(bottom:  10 ),
        child: tf_2(),
      ),
      Container(
        decoration: widget.decorationBackground,
        margin: EdgeInsets.only( right: widget.marginBetweenOtpField!),
        padding: widget.padding??EdgeInsets.only(bottom:  10 ),
        child: tf_3(),
      ),

      Container(
        decoration: widget.decorationBackground,
        margin: EdgeInsets.only( right: widget.marginBetweenOtpField!),
        padding: widget.padding??EdgeInsets.only(bottom:  10 ),
        child: tf_4(),
      ),
      Container(
        decoration: widget.decorationBackground,
        margin: EdgeInsets.only( right: widget.marginBetweenOtpField!),
        padding: widget.padding??EdgeInsets.only(bottom:  10 ),
        child: tf_5(),
      ),
      Container(
        decoration: widget.decorationBackground,
        // margin: EdgeInsets.only( right: widget.marginBetweenOtpField!),
        padding: widget.padding??EdgeInsets.only(bottom:  10 ),
        child: tf_6(),
      ),
    ]
    );

    return row;
  }

  double getExtraSpaceAtLeft(){
    var total = DeviceTools.getWidth(context);
    var allExtraLeftAndRight =  total - sizeOfOTPSixFields();
    var left = allExtraLeftAndRight/2.0;
    // Log.i( "getExtraSpaceAtLeft() " + left.toString() );

    var frameParent = 10; //margin at frame
    return left - frameParent;
  }


  double sizeOfOTPSixFields() {
    // var marginOutSide = 20;
    var tf = widget.widthOTP! * 6;

    var result =  tf + widget.marginBetweenOtpField! * 5;
    //Log.i( "sizeOfOTPSixFields() " + result.toString() );
    return result;
  }



  //------------------------------------------------------------------------ updateCallBack

  Future updateCallBack() async {
    String pin = tf1_txt + tf2_txt + tf3_txt + tf4_txt + tf5_txt + tf6_txt;

    //change
    widget.onChangeCode(pin);

    //complete
    bool isComplete = pin.length == widget.countNumber;
    if( isComplete ) {
      //  Log.i( "updateCallBack() - pin: " + pin );
      widget.onComplete(true);
    }
  }


}