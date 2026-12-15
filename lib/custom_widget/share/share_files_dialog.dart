
import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/theme/app_text_styles.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/core/utils/file_download/file_intent_helper.dart';
import 'package:fastor_app_ui_widget/custom_widget/button/button_app.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;



/// Lists the files of a document by name. Each row has its own share button
/// that fetches only that file (named from its URL by [fileNameFromUrl])
/// and opens the system share sheet.
///
/// Opened by [FileIntentHelper.shareManyUrl].
class ShareFilesDialog extends StatefulWidget {
  const ShareFilesDialog({
    super.key,
    required this.urls,
    required this.documentName,
  });

  final List<String> urls;
  final String documentName;

  /// File name shown for [url], e.g. `https://x.com/a/my%20file.pdf` gives
  /// `my file.pdf`.
  static String fileNameFromUrl(String url) {
    final uri = Uri.tryParse(url);
    final last = uri != null && uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last
        : p.basename(url);
    try {
      return Uri.decodeComponent(last);
    } catch (_) {
      return last;
    }
  }

  @override
  State<ShareFilesDialog> createState() => _ShareFilesDialogState();
}

class _ShareFilesDialogState extends State<ShareFilesDialog> {
  final Set<int> _loading = {};

  bool get _busy => _loading.isNotEmpty;

  String get _prefix => widget.documentName.trim().isEmpty
      ? ''
      : '${widget.documentName.trim()}_';

  Future<void> _shareOne(int index, BuildContext rowContext) async {
    final box = rowContext.findRenderObject() as RenderBox?;
    final origin = box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final url = widget.urls[index];

    setState(() => _loading.add(index));
    await FileIntentHelper.shareFromUrl(
      url: url,
      fileName: '$_prefix${ShareFilesDialog.fileNameFromUrl(url)}',
      sharePositionOrigin: origin,
    );
    if (mounted) setState(() => _loading.remove(index));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 8.w),
      backgroundColor: AppColors.backgroundCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'assets_docs.share_files'.tr(),
            style: AppTextStyles.font20Black500 ,
            textAlign: TextAlign.center,
          ),
          SizedBox( height: 4.h,),
          Text(
            'assets_docs.files_count'.tr() + "count : ${widget.urls.length}",
            style: AppTextStyles.font16Black500 ,
            textAlign: TextAlign.center,
          ),
          SizedBox( height: 16.h,),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 400.h ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: widget.urls.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, color: AppColors.boarderLineCardItem),
              itemBuilder: (_, index) => Builder(
                builder: (rowContext) => _FileRow(
                  name: ShareFilesDialog.fileNameFromUrl(widget.urls[index]),
                  isLoading: _loading.contains(index),
                  onShare: _busy ? null : () => _shareOne(index, rowContext),
                ),
              ),
            ),
          ),
          SizedBox( height: 24.h ,),
          ButtonApp(
              'cancel', () => Navigator.of(context).pop( )

          ),
        ],
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.name,
    required this.isLoading,
    required this.onShare,
  });

  final String name;
  final bool isLoading;
  final VoidCallback? onShare;

  static const _imageExtensions = {'.jpg', '.jpeg', '.png', '.gif', '.webp', '.heic'};

  IconData get _icon {
    final extension = p.extension(name).toLowerCase();
    if (_imageExtensions.contains(extension)) return Icons.image_outlined;
    if (extension == '.pdf') return Icons.picture_as_pdf_outlined;
    return Icons.insert_drive_file_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onShare,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          children: [
            Icon(_icon, color: AppColors.primary, size: 22.r),
            SizedBox( width: 10.w  ,),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12BlackMedium,
              ),
            ),
            SizedBox( width: 8.w ,),
            SizedBox.square(
              dimension: 24.r,
              child: isLoading
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : Icon(
                      Icons.share_outlined,
                      size: 20.r,
                      color: onShare == null
                          ? AppColors.textColor
                          : AppColors.primary,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
