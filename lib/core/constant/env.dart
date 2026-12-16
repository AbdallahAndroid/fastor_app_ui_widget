var isTestEnvironment = false ;
var isLiveEnvironment = ! isTestEnvironment;



class env {
  static String countryCodeDefault = "+966";

  static var isTest = isTestEnvironment;
  static var isLive = ! isTestEnvironment;
  static var databaseOfflineVersion = 1;

  static var googleApiKeyPlaces = "";


  ///----------------------------------------------------------- assets

  static var  assetPlaceholderPickerDefault =  "/assets/image/placeholderTransparentLogoBlack.png" ;

}