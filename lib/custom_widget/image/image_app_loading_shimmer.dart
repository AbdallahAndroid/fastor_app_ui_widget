import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/custom_widget/image/image_app_shimmer.dart';
import 'package:flutter/material.dart';

/// Shows [ImageAppShimmer] until [imageProvider] has its first frame, then fades out.
///
/// It listens to the same image stream that [ImageApp] paints, so the image is not
/// downloaded twice (same cache key). An image already in the cache shows no shimmer
/// at all. On error the shimmer is removed, so the placeholder behind stays visible.
class ImageAppLoadingShimmer extends StatefulWidget {
  const ImageAppLoadingShimmer({
    super.key,
    required this.imageProvider,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  final ImageProvider imageProvider;
  final double width;
  final double height;
  final BorderRadiusGeometry? borderRadius;

  @override
  State<ImageAppLoadingShimmer> createState() => _ImageAppLoadingShimmerState();
}

class _ImageAppLoadingShimmerState extends State<ImageAppLoadingShimmer> {
  static const String _tag = 'ImageAppLoadingShimmer';

  late final ImageStreamListener _listener =
      ImageStreamListener(_onImage, onError: _onError);
  ImageStream? _imageStream;
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listen();
  }

  @override
  void didUpdateWidget(covariant ImageAppLoadingShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageProvider != widget.imageProvider) {
      _listen();
    }
  }

  @override
  void dispose() {
    _imageStream?.removeListener(_listener);
    super.dispose();
  }

  void _listen() {
    final newStream =
        widget.imageProvider.resolve(createLocalImageConfiguration(context));
    if (newStream.key == _imageStream?.key) return;

    _imageStream?.removeListener(_listener);
    _imageStream = newStream;
    _isLoading = true;
    _imageStream!.addListener(_listener);
  }

  void _onImage(ImageInfo info, bool synchronousCall) {
    info.dispose(); // only the "loaded" signal is needed, ImageApp paints the image
    if (!mounted) return;
    if (synchronousCall) {
      _isLoading = false; // cached image, called before the first build
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _onError(Object error, StackTrace? stackTrace) {
    // an error listener hides the framework's own error report, so log it here
    Log.k(_tag, 'image failed to load: $error');
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _isLoading
            ? ImageAppShimmer(
                key: const ValueKey('image_app_shimmer'),
                width: widget.width,
                height: widget.height,
                borderRadius: widget.borderRadius,
              )
            : const SizedBox.shrink(key: ValueKey('image_app_loaded')),
      ),
    );
  }
}
