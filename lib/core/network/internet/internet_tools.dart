import 'dart:async';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';


class InternetTools {

  static Future<bool> isConnected() async {
    //check if web
    if( DeviceTools.isPlatformWeb() ) {
      // Log.i("isConnected() - is web - stop");
      return true;
    }

    //check in mobile
    // internet_connection_checker 3.x: the unnamed constructor was removed,
    // use the singleton "instance" instead of "InternetConnectionChecker()"
    bool result = await InternetConnectionChecker.instance.hasConnection;
    return result;
  }


  static Future<bool> isNotConnected() async {
    return ! await isConnected();
  }


}
