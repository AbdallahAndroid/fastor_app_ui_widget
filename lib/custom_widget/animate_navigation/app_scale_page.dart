import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'constant/app_motion.dart';

/// Zoom in: the new page grows from [beginScale] to full size while it
/// fades in.
class AppScalePage extends CustomTransitionPage<void> {
  AppScalePage({
    required super.child,
    double beginScale = 0.9,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: AppMotion.medium,
         reverseTransitionDuration: AppMotion.medium,
         transitionsBuilder: (context, animation, secondaryAnimation, child) =>
             FadeTransition(
               opacity: _opacity.animate(animation),
               child: ScaleTransition(
                 scale: Tween<double>(
                   begin: beginScale,
                   end: 1,
                 ).chain(_scaleCurve).animate(animation),
                 child: child,
               ),
             ),
       );

  static final Animatable<double> _opacity = CurveTween(curve: AppMotion.enter);
  static final Animatable<double> _scaleCurve = CurveTween(
    curve: AppMotion.emphasized,
  );
}
