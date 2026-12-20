import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'constant/app_motion.dart';
/// The side the new page slides in from. [start] and [end] follow the text
/// direction, so [end] is the right side in English and the left in Arabic.
enum AppSlideFrom { start, end, top, bottom }

/// The new page slides in over the old one from one side of the screen.
class AppSlidePage extends CustomTransitionPage<void> {
  AppSlidePage({
    required super.child,
    AppSlideFrom from = AppSlideFrom.end,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: AppMotion.medium,
         reverseTransitionDuration: AppMotion.medium,
         transitionsBuilder: (context, animation, secondaryAnimation, child) =>
             SlideTransition(
               position: Tween<Offset>(
                 begin: _beginOffset(from),
                 end: Offset.zero,
               ).chain(_curve).animate(animation),
               // SlideTransition flips the x offset only when it is given
               // the text direction.
               textDirection: Directionality.of(context),
               child: child,
             ),
       );

  static final Animatable<double> _curve = CurveTween(
    curve: AppMotion.emphasized,
  );

  static Offset _beginOffset(AppSlideFrom from) => switch (from) {
    AppSlideFrom.start => const Offset(-1, 0),
    AppSlideFrom.end => const Offset(1, 0),
    AppSlideFrom.top => const Offset(0, -1),
    AppSlideFrom.bottom => const Offset(0, 1),
  };
}
