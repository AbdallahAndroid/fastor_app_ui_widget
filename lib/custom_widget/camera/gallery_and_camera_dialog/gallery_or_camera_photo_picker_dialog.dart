// import 'package:fastor_app_ui_widget/core/utils/theme/ColorProject.dart';
// import 'package:fastor_app_ui_widget/core/utils/theme/FontProject.dart';
// import 'package:fastor_app_ui_widget/core/utils/theme/app_dimension.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';
import 'package:fastor_app_ui_widget/core/resource/font_project.dart';
import 'package:fastor_app_ui_widget/custom_widget/button/button_app.dart';

import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/camera/gallery_and_camera_dialog/logic/gallery_controller.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

typedef PickerResultCameraCallback = Function(XFile xFile);
typedef PickerResultGalleryMultiFileCallback = Function( List<XFile> xFiles );
typedef PickerResultGalleryCallback = Function(XFile xFile);

class GalleryOrCameraPhotoPickerDialog {

  /// Was AwesomeDialog(dialogType: noHeader, animType: bottomSlide).show().
  /// Rebuilt on Flutter's own AlertDialog + showGeneralDialog so package:awesome_dialog
  /// is no longer needed: it pulled rive 0.11 -> rive_common, whose Android module is
  /// compiled against android-31 and AGP 9 rejects.
  ///
  /// Kept identical: dialog background colour, dialog width, the title and its text
  /// style, and both ButtonApp buttons with their callbacks.
  static show ({
    required BuildContext context,
    required PickerResultCameraCallback callbackCamera,
    required PickerResultGalleryCallback callbackGallery,
    required String assetNamePlaceholder,
  }){

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),

      /// AnimType.bottomSlide: card rises from the bottom while the scrim fades in.
      transitionBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },

      pageBuilder: (dialogContext, _, __) => AlertDialog(
        backgroundColor: AppColors.backgroundDialog,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

        /// title
        title: Text(
          "Picker Image".tra(),
          textAlign: TextAlign.center,
          style: TextStyle(
              color: AppColors.textColor,
              fontFamily: FontProject.w700,
              fontSize: 24.sp
          ),
        ),

        /// SizedBox reproduces AwesomeDialog's `width:` argument.
        /// Button order matches awesome_dialog's footer, which drew btnCancel
        /// before btnOk -- i.e. Gallery then Camera. Swap the two children to reorder.
        content: SizedBox(
          width: AppDimension.dialogWidth(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [

              /// gallery
              ButtonApp(
                "Gallery".tra(), () async {
                  Navigator.pop(dialogContext);
                  await GalleryController.attachClick(
                      context: context,
                      btnCamera: callbackCamera,
                      btnGallery: callbackGallery,
                      assetNamePlaceholder: assetNamePlaceholder
                  );
                },
                width: 120.wr,
              ),

              /// camera
              ButtonApp(
                "Camera".tra(), () async {
                  Navigator.pop(dialogContext);
                  await GalleryController.cameraClick(
                      context: context,
                      btnCamera: callbackCamera,
                      btnGallery: callbackGallery,
                      assetNamePlaceholder: assetNamePlaceholder
                  );
                },
                width: 120.wr,
              ),

            ],
          ),
        ),
      ),
    );
  }

}
