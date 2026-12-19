/**
    | Weight Number | Common Name               |
    | ------------- | ------------------------- |
    | **100**       | Thin / Hairline           |
    | **200**       | Extra Light / Ultra Light |
    | **300**       | Light                     |
    | **400**       | Normal / Regular          |
    | **500**       | Medium                    |
    | **600**       | Semi Bold / Demi Bold     |
    | **700**       | Bold                      |
    | **800**       | Extra Bold / Ultra Bold   |
    | **900**       | Black / Heavy             |

 */
class FontProject {

  /**
      static var light300 = "Montserrat-Light.ttf";
      static var regular400 =  "Montserrat-Regular.ttf";
      static var medium500 = "Montserrat-Medium.ttf";
      static var semibold600 = "Montserrat-SemiBold.ttf";
      static var bold700 = "Montserrat-Bold.ttf";

   */

  static var w300 = "Montserrat-Light.ttf";
  static var w400 =  "Montserrat-Regular.ttf";
  static var w500 = "Montserrat-Medium.ttf";
  static var w600 = "Montserrat-SemiBold.ttf";
  static var w700 = "Montserrat-Bold.ttf";
  static var w800 = "Montserrat-ExtraBold.ttf";
  static var w900 = "Montserrat-Black.ttf";

  ///-------------------------------------- input

  static String get textField => w500;

  static  String primary = w400;
  static  List<String> fallback = [w400];
}