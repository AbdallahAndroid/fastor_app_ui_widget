
import 'package:fastor_app_ui_widget/core/constant/env.dart';
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/picker/attach_tools.dart';
import 'package:fastor_app_ui_widget/core/picker/capture_tools.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';
import 'package:fastor_app_ui_widget/core/resource/font_project.dart';
import 'package:fastor_app_ui_widget/core/utils/boarder/border_radius_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/core/tablet_phone_size.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/custom_widget/button/button_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/camera/gallery_and_camera_dialog/gallery_or_camera_photo_picker_dialog.dart';
import 'package:fastor_app_ui_widget/custom_widget/effect/card/glass/effect_glass_background_card.dart';
import 'package:fastor_app_ui_widget/custom_widget/scaffold/scaffold_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/text/text_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/toast/tools_toast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';

class GalleryCameraVideoDialog  {

  static void show ( {
    required BuildContext context,
    required PickerResultCameraCallback callback ,
  } ) {

    showDialog(
      context: context,
      barrierColor: AppColors.backgroundDialogFixingPreviousScreenInCaseWhite,
      barrierDismissible:  false,
      builder: (BuildContext context) {
        return _GalleryCameraVideoDialog(
          callback: callback,
        );

      },
    );
  }


  static void showTypeSingleFile ( {
    required BuildContext context,
    required PickerResultCameraCallback callback ,
  } ) {

    showDialog(
      context: context,
      barrierColor: AppColors.backgroundDialogFixingPreviousScreenInCaseWhite,
      // barrierDismissible:  true ,
      builder: (BuildContext context) {
        return _GalleryCameraVideoDialog(
          callback: callback,
        );

      },
    );
  }

  static void showTypeMultiFile ( {
    required BuildContext context,
    required PickerResultCameraCallback callback ,
    required PickerResultGalleryMultiFileCallback callbackGalleryMultiFile,
  } ) {

    showDialog(
      context: context,
      barrierColor: AppColors.backgroundDialogFixingPreviousScreenInCaseWhite,
      // barrierDismissible:  true ,
      builder: (BuildContext context) {
        return _GalleryCameraVideoDialog(
          callback: callback,
          callbackGalleryMultiFile: callbackGalleryMultiFile,
        );

      },
    );
  }

}

class _GalleryCameraVideoDialog extends StatelessWidget {

  PickerResultCameraCallback callback ;
  PickerResultGalleryMultiFileCallback? callbackGalleryMultiFile;


  _GalleryCameraVideoDialog( { required this.callback ,  this.callbackGalleryMultiFile});


  @override
  Widget build(BuildContext context) {
    return ScaffoldApp(
      shapeTransparent: true ,
      shapeTransparentColor: Colors.transparent,
      body: Container(
        width: DeviceTools.getWidth(context),
        height: DeviceTools.getHeight(context),
        color: AppColors.backgroundDialogDismissAreaTypeEffectGlassPortrait , //Color(0x99000000), ///background all screen like dialog

        child: GestureDetector(
            onTap: (){
              Log.i("dismiss dialog tap outside area");
              Navigator.pop(context);
            },
            child:    Container(
                color: Colors.transparent,
                width: DeviceTools.getWidth(context),
                height: DeviceTools.getHeight(context),
                alignment: Alignment.center,

                /// content
                child: Center(

                  /// to prevent tap propagate to outside area
                  child: GestureDetector(
                    onTap: (){},
                    child: Container(
                      color: Colors.transparent,
                      child: cardMessageContentUI(context),
                    ),
                  ),
                )
            )),
      ),
    );
  }


  cardMessageContentUI(BuildContext context ) {
    return EffectGlassBackgroundCard(
      radiusBorder: BorderRadiusTools.get( radius_all: 40.r ),
      width: AppDimension.dialogWidth(),
      height: 300.h ,
      child: Container(
        padding: EdgeInsets.all( 24.h ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox( height: 8.h,),

            /// title
            TextApp( "Picker Image or Video".tr() ,//  "Picker Media".tr(),
              textAlign: TextAlign.center,
              fontSize: 18.spt,
              fontFamily: FontProject.w700,
            ),
            SizedBox( height: 32.h ,),

            ///  buttons
            buttonGallery(context),
            SizedBox( height: 8.h ,),
            buttonCamera (context),
            SizedBox( height: 8.h ,),
            buttonVideo(context),

          ],
        ),
      ),
    );
  }

  buttonCamera(BuildContext context ){
    return _ButtonGallery(
      title: 'Camera'.tr(),
      onPressed: () async {
        await CaptureTools.captureImageByCamera(
            AssetImage( env.assetPlaceholderPickerDefault),(bool status, String msg, String filePath, Image? image, XFile? xFile) async {

          //check failed picked
          if( status == false ) {
            //return failed
            ToolsToast.top(context, msg);
            return;
          }
          //check failed picked
          if( xFile == null ) {
            //return failed
            ToolsToast.top(context, "Failed To Upload Image Captured".tra()  );
            return;
          }

          /// dismiss dialog
          Navigator.pop(context);

          // success
          callback(xFile);

        });
      },
    );
  }

  buttonVideo(BuildContext context ){
    return _ButtonGallery(
      title: 'Video'.ar("فيديو"),
      onPressed: () async {
        await CaptureTools.captureVideo( AssetImage( env.assetPlaceholderPickerDefault),
                (bool status, String msg, String filePath, Image? image, XFile? xFile) async {

              //check failed picked
              if( status == false ) {
                //return failed
                ToolsToast.top(context, msg);
                return;
              }
              //check failed picked
              if( xFile == null ) {
                //return failed
                ToolsToast.top(context, "Failed To Upload Image Captured".tra()  );
                return;
              }

              /// dismiss dialog
              Navigator.pop(context);

              // success
              callback(xFile);

            });
      },
    );
  }



  buttonGallery(BuildContext context ){
    return _ButtonGallery(
      title: 'Gallery'.tr(),
      onPressed: () async {

        if( callbackGalleryMultiFile != null ) {
          await _pickerTypeMediaMultiFile(context);
        } else {
          await _pickerTypeMediaSingleFile(context);
        }
      },
    );
  }


  _pickerTypeMediaMultiFile(BuildContext context) async {
    await AttachTools.typePickerMultiMedia(

        callBack: (bool status,  List<XFile>? xFiles) async {

          //check failed picked
          if( status == false || xFiles == null || xFiles.isEmpty ) {
            //return failed
            // ToolsToast.top(context,  "Failed to attach media".ar("لم يتم عملية ارفاق الملفات") );
            return;
          }

          /// dismiss dialog
          Navigator.pop(context);

          // success
          callbackGalleryMultiFile!(xFiles);
        });
  }


  _pickerTypeMediaSingleFile(BuildContext context) async {
    await AttachTools.typePickerSingleMedia(
        placeHolder: AssetImage( env.assetPlaceholderPickerDefault),
        callBack:  (bool status, String msg, String filePath, Image? image, XFile? xFile) async {

          //check failed picked
          if( status == false ) {
            //return failed
            ToolsToast.top(context, msg);
            return;
          }
          //check failed picked
          if( xFile == null ) {
            //return failed
            ToolsToast.top(context, "Failed To Upload Image Captured".tra()  );
            return;
          }

          /// dismiss dialog
          Navigator.pop(context);

          // success
          callback(xFile);
        });
  }

}

///--------------------------------------------------------------------------- button

class _ButtonGallery  extends StatelessWidget {

  String title;
  VoidCallback onPressed;

  _ButtonGallery({
    required this.title,
    required this.onPressed
  });

  @override
  Widget build(BuildContext context) {
    return ButtonApp(   title,  onPressed,
      width: AppDimension.dialogWidth() ,
      height: 52.hr,
    );
  }

}