import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/core/utils/values/tools_validation.dart';
import 'package:flutter/material.dart';

class ValidatorApp {

  //--------------------------------------------------------------------- default

  /**
   * "d" means default
   */
  static FormFieldValidator<String> d({String? error_text}){

    error_text ??= "Missed";

    return ( textValidator) {
      if ( textValidator == null || textValidator.isEmpty) {
        return error_text;
      }
      return null;
    };
  }


  static FormFieldValidator<String> error( {String? error_text} ){

    error_text ??= "Missed";

    return ( textValidator) {
      if ( textValidator == null || textValidator.isEmpty) {
        return error_text;
      }
      return null;
    };
  }

  //------------------------------------------------------------------- special

  static FormFieldValidator<String> mobile( {String? error_text}){

    error_text ??= "Missed";

    return ( text ) {

      if ( ToolsValidation.isPhoneMobileValid( text) == false ) {
        return error_text;
      }

      return null;
    };
  }



  static FormFieldValidator<String> pass( {String? error_text} ){

    error_text ??= "Missed";

    return ( text ) {

      if ( ToolsValidation.isPasswordValid( text) == false ) {
        return error_text;
      }

      return null;
    };
  }


  static FormFieldValidator<String> name( {String? error_text} ){

    error_text ??= "Missed";

    return ( text ) {

      if ( ToolsValidation.isName( text) == false ) {
        return error_text;
      }

      return null;
    };
  }


  static FormFieldValidator<String> nameFull( {String? error_text} ){

    error_text ??= "Missed";

    return ( text ) {

      if ( ToolsValidation.isNameFull( text) == false ) {
        return error_text;
      }

      return null;
    };
  }


  static FormFieldValidator<String> moreThan2( {String? error_text}){

    error_text ??= "Missed";

    return ( text ) {

      if ( ToolsValidation.isMoreThan2( text) == false ) {
        return error_text;
      }

      return null;
    };
  }

  static FormFieldValidator<String> email( {String? error_text}){

    error_text ??= "Missed";

    return ( text ) {

      if ( ToolsValidation.isEmail( text) == false ) {
        return error_text;
      }

      return null;
    };
  }

  static FormFieldValidator<String> emailOrPhone( {String? error_text}){

    error_text ??= "Missed";

    return ( text ) {

      bool isPhoneOrEmail = ToolsValidation.isEmail( text) || ToolsValidation.isPhoneMobileValid( text);
      if ( isPhoneOrEmail == false ) {
        return error_text;
      }

      return null;
    };
  }
  //-----------------------------------------------------------------------  by lengh

  static FormFieldValidator<String> min(int len ){

    String error_text = "Missed";

    return ( text ) {

      if ( ToolsValidation.isEmpty( text) == false ) {
        return error_text;
      }

      //min
      if (   text!.length < len ) {
        return error_text;
      }

      return null;
    };
  }


  static FormFieldValidator<String> max(int len ){

    String error_text = "Missed";

    return ( text ) {

      if ( ToolsValidation.isEmpty( text) == false ) {
        return error_text;
      }

      //max
      if (   text!.length > len ) {
        return error_text;
      }

      return null;
    };
  }


  static FormFieldValidator<String> equal(int len ){

    String error_text = "Missed";

    return ( text ) {

      if ( ToolsValidation.isEmpty( text) == false ) {
        return error_text;
      }

      //equal
      if (   text!.length != len ) {
        return error_text;
      }

      return null;
    };
  }

  ///------------------------------------------------------ email


  /**
      200B Zero Width Space: مسافة عرضها صفر
      200C Zero Width Non-Joiner: بيمنع الحروف إنها تتوصل ببعض
      200D Zero Width Joiner: بيوصل الحروف (بيستخدم في الإيموجي)
      200E Left-to-Right Mark (LRM)
      200F Right-to-Left Mark (RLM) ⬅️ ده اللي كان في اللوج بتاعك
   */
  static String cleanInvisibleChars(String? input) =>
      (input ?? '').replaceAll(RegExp(r'[\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]'), '').trim();


  static String? validateEmailAdvanced(String? value, {String? message}) {
    // iOS QuickType / AutoFill adds a trailing space, and an Arabic keyboard
    // adds invisible direction marks.
    final email = cleanInvisibleChars(value);
    if (email.isEmpty) {
      return message ?? 'requiredField'.tr();
    } else if (!RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$",
    ).hasMatch(email)) {
      Log.i("validateEmail - emailNotValid email: $email");
      return message ?? 'emailNotValid'.tr();
    }
    Log.i("validateEmail - email: $email - good (return null)");
    return null;
  }
}