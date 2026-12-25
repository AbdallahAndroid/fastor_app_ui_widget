import 'package:fastor_app_ui_widget/core/network/logger/dio_logger_enum.dart';

var isTestEnvironment = false ;
var isLiveEnvironment = ! isTestEnvironment;



class env {
  static String countryCodeDefault = "+966";

  static var isTest = isTestEnvironment;
  static var isLive = ! isTestEnvironment;
  static var databaseOfflineVersion = 1;

  ///---------------------------------------------- dio logger

  static DioLoggerEnum dioLoggerEnum = DioLoggerEnum.pretty;

  static var googleApiKeyPlaces = "";


  ///----------------------------------------------------------- assets

  static var  assetPlaceholderPickerDefault =  "/assets/image/placeholderTransparentLogoBlack.png" ;

}