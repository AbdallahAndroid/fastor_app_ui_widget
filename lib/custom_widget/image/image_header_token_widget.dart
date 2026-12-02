import 'package:cached_network_image/cached_network_image.dart';
import 'package:fastor_app_ui_widget/core/cache/user_helper.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:flutter/material.dart';

/// An image inside a chat bubble.
///
/// The attachment url is an API route, and `CachedNetworkImage` does not go
/// through the app's Dio client, so the Bearer token is added to the image
/// request here.
class ImageHeaderTokenWidget extends StatefulWidget {
  final String url;

  const ImageHeaderTokenWidget({super.key, required this.url});

  @override
  State<ImageHeaderTokenWidget> createState() => _ImageHeaderTokenWidgetState();
}

class _ImageHeaderTokenWidgetState extends State<ImageHeaderTokenWidget> {
  // Created once per widget, not in build, so a rebuild does not read the
  // secure storage again.


  @override
  Widget build(BuildContext context) {
   var  token = UserHelper.getToken();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: CachedNetworkImage(
        imageUrl: widget.url,
        cacheKey: widget.url ,
        httpHeaders: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
        fit: BoxFit.cover,
        placeholder: (context, url) =>
        const _ImagePlaceholder.loading(),
        errorWidget: (context, url, error) =>
        const _ImagePlaceholder.error(),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final bool isLoading;

  const _ImagePlaceholder.loading() : isLoading = true;

  const _ImagePlaceholder.error() : isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: isLoading
          ? SizedBox(
              width: 24.w,
              height: 24.w,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.broken_image_outlined, color: Colors.grey, size: 24.w),
    );
  }
}
