import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Shimmer skeleton of [ImageApp]: one rounded bone with the size of the image.
/// Shown above the image while a network url is still loading.
class ImageAppShimmer extends StatelessWidget {
  const ImageAppShimmer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  final double width;
  final double height;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: Bone(width: width, height: height, borderRadius: borderRadius),
    );
  }
}
