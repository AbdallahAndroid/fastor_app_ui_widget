//
import 'dart:io';

import 'package:fastor_app_ui_widget/core/network/config/network_config.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_change_size/listener_change_device_size.dart';
import 'package:flutter/material.dart';


import 'package:cached_network_image/cached_network_image.dart';

import 'package:fastor_app_ui_widget/core/utils/boarder/border_radius_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';

import 'package:fastor_app_ui_widget/custom_widget/empty_view/empty_view.dart';
import 'package:fastor_app_ui_widget/custom_widget/image/image_app_loading_shimmer.dart';


class ImageApp extends StatelessWidget  {


  String tag = "ImageApp";

  //------------------------------------------------------ constructor

  BuildContext context;

  //required
  double width = 0;
  double height = 0;

  //optional
  AssetImage? assetAspectRatio;
  AssetImage? assetBackground ;
  String? urlAspectRation;
  String? urlBackground;

  /// one source for the image, its type is detected automatically:
  ///   - network url ("http..." / "https...")
  ///   - file in device storage ("/..." or "file://...")
  ///   - asset ("assets/...")
  /// shown in mode "background" (uses "boxFitBackground"),
  /// ignored when "urlBackground" or "assetBackground" is set
  String? path;

  double? radiusAll = 0 ;
  double? radiusTopLeft;
  double? radiusTopRight ;
  double? radiusBottomLeft;
  double? radiusBottomRight;

  Color? colorBackground;
  EdgeInsets? padding;
  EdgeInsets? margin;
  double? opacity   ;
  bool? responsiveAuto = false ;
  BoxFit? boxFitBackground;

  //gravity
  Alignment? gravityLayoutAlignment = Alignment.center;

  //radius
  late BorderRadius boarderRadius;

  // is url or asseat found
  bool isAssestFound = false;
  bool isUrlFound = false;
  @Deprecated( "not at this version")
  bool isBothUrlAndAssetFound = false;

  //mode
  bool isModeAspectRatio = false;
  bool isModeBackground = false;
  bool isModeBoth = false;  //both "isModeAspectRatio" and "isModeBackground"

  VoidCallback? onPressed;

  /// same as "onPressed", used when "onPressed" is null (same name as CustomNetworkImage)
  final void Function()? onTap;

  /// shown while the url image is loading (same as Image.loadingBuilder)
  final Widget Function(BuildContext, Widget, ImageChunkEvent?)? loadingBuilder;

  /// shown when the url image fails to load: (context, url, error)
  final Widget Function(BuildContext, String, dynamic)? errorWidget;

  ImageApp( {
    required this.context,
    required double  this.width,
    required double  this.height,
    VoidCallback? this.onPressed,
    AssetImage? this.assetAspectRatio,  //src
    AssetImage? this.assetBackground,
    String? this.urlAspectRation, //src
    String? this.urlBackground,
    String? this.path,
    double? this.radiusAll ,
    double? this.radiusTopLeft ,
    double? this.radiusTopRight ,
    double? this.radiusBottomLeft ,
    double? this.radiusBottomRight ,
    Color? this.colorBackground,
    EdgeInsets? this.padding,
    EdgeInsets? this.margin,
    double? this.opacity,
    Alignment? this.gravityLayoutAlignment,
    bool? this.responsiveAuto,
    BoxFit? this.boxFitBackground,
    this.onTap,
    this.loadingBuilder,
    this.errorWidget,
  });


  //----------------------------------------------------------------------- public : set image Url

  void setImageBackgroundUrl(String updateUrl ) {
    // Log.i( "setImage() update: " + update.image.toString() );
    // setState(() {
    this.urlBackground = updateUrl;
    // });
  }


  void setImageAspectRationUrl(String updateUrl ) {
    // Log.i( "setImage() update: " + update.image.toString() );
    // setState(() {
    this.urlAspectRation = updateUrl;
    // });
  }

  //---------------------------------------------------------------- public : is visible

  bool isVisibleWidget(BuildContext context){
    try {
      bool isFound = context != null;
      return isFound;
    } on Error catch(er){
      Log.k(tag, "isVisibleWidget()  Error "   + er.toString()  );
      return false;
    } on Exception catch(ex){
      Log.k(tag, "isVisibleWidget()  Exception "   + ex.toString()  );
      return false;
    }
  }
  //-------------------------------------------------------- public method

  late ImageProvider imageProviderChoosed;


  //------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    // Log.k(tag, "build()  image.width: " + width.toString()  );

    //init
    initValues();
    _autoResponsive();



    if(boarderRadius != null ) {
      return ClipRRect(
        borderRadius: boarderRadius!,
        child: getContent(),
      );
    }
    return getContent();
  }


  Widget getContent() {

    var stack =  Stack( children: [

      //size
      EmptyView.colored( width , height,  colorBackground!),

      /**
       * why make mode "aspectRation" behind the mode "background" ?
       *    - answer: i use the asset of "aspectRatio" as the placeholder
       */
      Align( child: getViewModeAspectRatio(), alignment: Alignment.center  ),

      //image
      getViewModeBackground(),

      //shimmer above everything while the network image is loading
      getViewLoadingShimmer(),

    ],);

    var  sizeBox = SizedBox(child:  stack, width: width, height: height );
    return sizeBox;
  }

  //------------------------------------------------------------- fix change size device

  void _autoResponsive(){
    //check not need ("null" means not set -> off, same as the default "false")
    if( responsiveAuto != true ){
      return;
    }

    //
    ListenerChangeDeviceSize( context,
        orginal_width: width,
        orginal_height: height,
        changeCallBack: (widthNew, heightNew) {
          width = widthNew;
          height = heightNew ;

          // //refresh
          // setState(() {
          //
          // });
        }
    );
  }

  //-------------------------------------------------------------   init values

  void initValues() {
    //path: network url, storage file or asset
    _applyPath();

    //check what found
    chooseUrl();
    chooseAssetName();
    initIsBoth();


    //set default color
    colorBackground ??= Colors.transparent;

    //set deafult space
    padding ??= EdgeInsets.zero;
    margin ??= EdgeInsets.zero;

    //radius
    radiusAll ??= 0;
    boarderRadius = BorderRadiusTools.get(
      radius_all: radiusAll,
      radius_topLeft: radiusTopLeft,
      radius_topRight: radiusTopRight,
      radius_bottomLeft: radiusBottomLeft,
      radius_bottomRight: radiusBottomRight,
    );
  }


  void initIsBoth() {
    if( isModeBackground &&  isAssestFound ) {
      isModeBoth = true;
    }
    if ( isUrlFound && isAssestFound ) {
      isBothUrlAndAssetFound = true;
    }
  }

  //-------------------------------------------------------  Widget

  Widget getViewModeBackground() {
    //check not found background
    if( isModeBackground == false  ) {
      return EmptyView.zero();
    }

    //init type
    _setImageProviderModeBackground();

    //url with loading / error builder
    if( _isUseImageBuilder(urlBackground) ) {
      var contBuilder = Container(
        width: width,
        height: height,
        decoration: BoxDecoration( borderRadius: boarderRadius ),
        child: _getImageWithBuilder(urlBackground!, getBoxFitBackground()),
      );
      return clickOnThisArea(contBuilder);
    }

    //return view
    var cont =   Container(
      alignment: gravityLayoutAlignment,
      padding: padding,
      // margin: margin,
      width: width,
      height: height,
      child: EmptyViewSizeImage(), //EmptyView.empty(width, height),
      decoration: BoxDecoration(
          borderRadius: boarderRadius,
          // color: colorBackground, //must remove this line to can show the  asset at aspect mode behind the background url
          image: DecorationImage(
              image: imageProviderChoosed,
              fit: getBoxFitBackground()
            //fit:  BoxFit.fill, // like android not crop
            //fit:  BoxFit.cover,  //make crop the image to be good quality , even it crop
          )
      ),
    );

    return clickOnThisArea(cont);
  }


  /// shimmer while the network image (url) is loading.
  /// not used for storage file / asset, and not when the caller set its own
  /// "loadingBuilder" (it decides what is shown while loading)
  Widget getViewLoadingShimmer() {
    if( loadingBuilder != null ) {
      return EmptyView.zero();
    }

    //same url that is painted: the background one on top, otherwise the aspect ratio one
    String? url;
    if( isModeBackground && isValid(urlBackground) ) {
      url = urlBackground;
    } else if( isValid(urlAspectRation) ) {
      url = urlAspectRation;
    }
    if( url == null || isNetworkPath(url) == false ) {
      return EmptyView.zero();
    }

    return ImageAppLoadingShimmer(
      imageProvider: _getImageProviderUrl(url),
      width: width,
      height: height,
      borderRadius: boarderRadius,
    );
  }

  BoxFit getBoxFitBackground(){

    //check have customer
    if( boxFitBackground != null ) {
      return   boxFitBackground!;
    }

    return BoxFit.fill;
  }

  Widget getViewModeAspectRatio() {
    //check not found background
    if( isModeAspectRatio == false  ) {
      return EmptyView.zero();
    }

    //init type
    _setImageProviderModeAspectRatio();

    //Log.k(tag,  "getViewMode_aspectRatio() - boarderRadius: " + boarderRadius.toString() );

    //url with loading / error builder
    if( _isUseImageBuilder(urlAspectRation) ) {
      var contBuilder = Container(
        alignment: gravityLayoutAlignment,
        padding: padding,
        width: width,
        height: height,
        decoration: BoxDecoration( color: colorBackground, borderRadius: boarderRadius ),
        child: _getImageWithBuilder(urlAspectRation!, BoxFit.contain),
      );
      var sizeBoxBuilder = SizedBox(child:  contBuilder,
          width:  width + padding!.left + padding!.right,
          height:   height +  padding!.top + padding!.bottom
      );
      return clickOnThisArea(sizeBoxBuilder);
    }

    //return view
    var cont =   Container(
      alignment: gravityLayoutAlignment,
      padding: padding,
      // margin: margin,
      width: width,
      height: height,
      child:  EmptyViewSizeImage(),
      decoration: BoxDecoration(
          color: colorBackground,
          borderRadius: boarderRadius,
          image: DecorationImage(
            image: imageProviderChoosed,
            fit:  BoxFit.contain,

          )),


    );

    var sizeBox = SizedBox(child:  cont,
        width:  width + padding!.left + padding!.right,
        height:   height +  padding!.top + padding!.bottom
    );

    return clickOnThisArea(sizeBox);
  }



  //------------------------------------------------------------- setter image provider

  void _setImageProviderModeAspectRatio() {
    if( urlAspectRation != null   ) {
      imageProviderChoosed =  _getImageProviderUrlAspectRatio();
    } else  {
      imageProviderChoosed =  assetAspectRatio!;
    }
  }


  void _setImageProviderModeBackground() {
    if( urlBackground != null   ) {
      imageProviderChoosed =  _getImageProviderUrlBackground();
    } else {
      imageProviderChoosed =  assetBackground!;
    }
  }

  //------------------------------------------------------------ ImageProvider getter

  ImageProvider _getImageProviderUrlAspectRatio() {
    return _getImageProviderUrl(urlAspectRation!);
  }


  ImageProvider _getImageProviderUrlBackground( ){
    return _getImageProviderUrl(urlBackground!);
  }

  /// file in device storage -> FileImage, otherwise network -> CachedNetworkImageProvider
  ImageProvider _getImageProviderUrl(String url) {
    if( isFilePath(url) ) {
      return FileImage( File( cleanFilePath(url) ) );
    }
    return CachedNetworkImageProvider(
      url,
      headers: NetworkConfig.getHeaders(),
    );
  }

  //------------------------------------------------------------ path (network, storage file, asset)

  static bool isNetworkPath(String path) {
    var trimmed = path.trim();
    return trimmed.startsWith('http://') || trimmed.startsWith('https://');
  }

  static bool isFilePath(String path) {
    var trimmed = path.trim();
    return trimmed.startsWith('/') || trimmed.startsWith('file://');
  }

  static String cleanFilePath(String path) {
    var trimmed = path.trim();
    return trimmed.startsWith('file://') ? trimmed.substring(7) : trimmed;
  }

  /// set "urlBackground" (network or storage file) or "assetBackground" from "path"
  void _applyPath() {
    if( isValid(path) == false ) return;
    if( isValid(urlBackground) || assetBackground != null ) return;

    if( isNetworkPath(path!) || isFilePath(path!) ) {
      urlBackground = path!.trim();
    } else {
      assetBackground = AssetImage( path!.trim() );
    }
  }


  //------------------------------------------------------------ image with loading / error builder

  /// true when the url is used (not the asset) and "loadingBuilder" or "errorWidget" is set
  bool _isUseImageBuilder(String? url) {
    if( isValid(url) == false ) return false;
    return loadingBuilder != null || errorWidget != null;
  }

  Widget _getImageWithBuilder(String url, BoxFit fit) {
    return Image(
      image: imageProviderChoosed,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: loadingBuilder,
      errorBuilder: errorWidget == null
          ? null
          : (context, error, stackTrace) => errorWidget!(context, url, error),
    );
  }

  //------------------------------------------------------------ choose url, choose asset

  static bool isValid(String? str)
  {
    if (str == null) {
      return false;
    }
    if (str.length == 0) {
      return false;
    }
    if (str == "") {
      return false;
    }
    if (str == "null") {
      return false;
    }
    if ("null" == str.trim().toLowerCase()) {
      return false;
    }
    if (str == " ") {
      return false;
    }
    return true;
  }

  String chooseUrl() {
    if( isValid(urlAspectRation)   ) {
      isUrlFound = true;
      isModeAspectRatio = true;
      return urlAspectRation!;

    } else if (  isValid( urlBackground) ){
      // Log.k(tag,  "chooseUrl()  - isValid( urlBackground) - urlBackground: " + urlBackground.toString() );
      isUrlFound = true;
      isModeBackground = true;
      return urlBackground!;

    } else {
      isUrlFound = false;
      return "";
    }
  }


  String chooseAssetName() {
    if( assetAspectRatio != null  ) {
      isAssestFound  = true;
      isModeAspectRatio = true;
      return assetAspectRatio!.assetName;

    } else if (  assetBackground != null ){
      isAssestFound  = true;
      isModeBackground = true;
      return assetBackground!.assetName;

    } else {
      isAssestFound  = false;
      return "";
    }
  }

  //----------------------------------------------------------------- box fit

  BoxFit chooseFitBox() {
    if(  height > width ) {
      return BoxFit.fitWidth;
    } else {
      return BoxFit.fitWidth;
    }
  }


  //----------------------------------------------------------------- surround

  Widget EmptyViewSizeImage() {
    return EmptyView.empty(width, height);
  }


  Widget clickOnThisArea( Widget cont ) {


    var onClick = onPressed ?? onTap;
    if( onClick == null ) {
      return setSurroundWidget(cont);
    }

    var clickView =  GestureDetector(child:  cont,
      onTap: (){
        // Log.i( "clickOnThisArea() - onPressed: " + onPressed.toString() );
        onClick();
      },
    );

    //set margin here after click done
    return setSurroundWidget(clickView);
  }



  Widget setSurroundWidget(Widget view ) {
    //margin
    var mar =  Container( child:  view, margin: margin  );

    //opacity
    return setOpacity(mar);
  }


  Widget setOpacity(Widget view){
    if( opacity == null ) return view;

    return Opacity(opacity: opacity!, child:  view );
  }

  //-------------------------------------------------------- s

  String? getUrlVailed(){
    if(  isValid( urlBackground ) ) {
      return urlBackground;
    } else {
      return urlAspectRation;
    }
  }


}