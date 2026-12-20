import 'package:animations/animations.dart' show SharedAxisTransitionType;
import 'package:fastor_app_ui_widget/custom_widget/animate_navigation/app_fade_page.dart';
import 'package:fastor_app_ui_widget/custom_widget/animate_navigation/app_fade_through_page.dart';
import 'package:fastor_app_ui_widget/custom_widget/animate_navigation/app_scale_page.dart';
import 'package:fastor_app_ui_widget/custom_widget/animate_navigation/app_shared_axis_page.dart';
import 'package:fastor_app_ui_widget/custom_widget/animate_navigation/app_size_page.dart';
import 'package:fastor_app_ui_widget/custom_widget/animate_navigation/app_slide_page.dart';
import 'package:flutter/material.dart';

/// Every page transition you can choose when navigating, for example:
///
/// ```dart
/// GoRouterNavigator.pushNamedWithAnim(
///   context,
///   AuthRoutes.signup,
///   animation: AppPageAnimation.sizeVertical,
/// );
/// ```
///
/// The route must build its page with `GoRouterNavigator.pageWithAnim`.
enum AppPageAnimationTypeEnum {
  fadeThrough,
  fade,
  scale,
  sizeVertical,
  sizeHorizontal,
  slideFromEnd,
  slideFromStart,
  slideFromTop,
  slideFromBottom,
  sharedAxisHorizontal,
  sharedAxisVertical,
  sharedAxisScaled;

  /// Reads a value written with [name]; null when it is missing or unknown.
  static AppPageAnimationTypeEnum? fromName(String? value) {
    for (final animation in values) {
      if (animation.name == value) return animation;
    }
    return null;
  }

  Page<void> buildPage({
    required Widget child,
    required Decoration backdrop,
    LocalKey? key,
    String? name,
    Object? arguments,
    String? restorationId,
  }) {
    return switch (this) {
      AppPageAnimationTypeEnum.fadeThrough => AppFadeThroughPage(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        backdrop: backdrop,
        child: child,
      ),
      AppPageAnimationTypeEnum.fade => AppFadePage(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        child: child,
      ),
      AppPageAnimationTypeEnum.scale => AppScalePage(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        child: child,
      ),
      AppPageAnimationTypeEnum.sizeVertical => AppSizePage(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        axis: Axis.vertical,
        child: child,
      ),
      AppPageAnimationTypeEnum.sizeHorizontal => AppSizePage(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        axis: Axis.horizontal,
        child: child,
      ),
      AppPageAnimationTypeEnum.slideFromEnd => _slide(AppSlideFrom.end, child, key, name, arguments, restorationId),
      AppPageAnimationTypeEnum.slideFromStart => _slide(AppSlideFrom.start, child, key, name, arguments, restorationId),
      AppPageAnimationTypeEnum.slideFromTop => _slide(AppSlideFrom.top, child, key, name, arguments, restorationId),
      AppPageAnimationTypeEnum.slideFromBottom => _slide(AppSlideFrom.bottom, child, key, name, arguments, restorationId),
      AppPageAnimationTypeEnum.sharedAxisHorizontal => _sharedAxis(SharedAxisTransitionType.horizontal, backdrop, child, key, name, arguments, restorationId),
      AppPageAnimationTypeEnum.sharedAxisVertical => _sharedAxis(SharedAxisTransitionType.vertical, backdrop, child, key, name, arguments, restorationId),
      AppPageAnimationTypeEnum.sharedAxisScaled => _sharedAxis(SharedAxisTransitionType.scaled, backdrop, child, key, name, arguments, restorationId),
    };
  }

  static Page<void> _slide(
    AppSlideFrom from,
    Widget child,
    LocalKey? key,
    String? name,
    Object? arguments,
    String? restorationId,
  ) => AppSlidePage(
    key: key,
    name: name,
    arguments: arguments,
    restorationId: restorationId,
    from: from,
    child: child,
  );

  static Page<void> _sharedAxis(
    SharedAxisTransitionType type,
    Decoration backdrop,
    Widget child,
    LocalKey? key,
    String? name,
    Object? arguments,
    String? restorationId,
  ) => AppSharedAxisPage(
    key: key,
    name: name,
    arguments: arguments,
    restorationId: restorationId,
    type: type,
    backdrop: backdrop,
    child: child,
  );
}
