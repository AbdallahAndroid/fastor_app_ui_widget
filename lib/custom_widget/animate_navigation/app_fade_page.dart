import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'constant/app_motion.dart';


/// Plain cross-fade: the new page fades in on top of the old one.
class AppFadePage extends CustomTransitionPage<void> {
  AppFadePage({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: AppMotion.medium,
         reverseTransitionDuration: AppMotion.medium,
         transitionsBuilder: (context, animation, secondaryAnimation, child) =>
             FadeTransition(opacity: _opacity.animate(animation), child: child),
       );

  static final Animatable<double> _opacity = CurveTween(
    curve: AppMotion.standard,
  );
}
