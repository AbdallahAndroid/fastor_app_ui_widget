import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'constant/app_motion.dart';

class AppFadeThroughPage extends CustomTransitionPage<void> {
  AppFadeThroughPage({
    required super.child,
    required Decoration backdrop,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: AppMotion.medium,
         reverseTransitionDuration: AppMotion.medium,
         transitionsBuilder: (context, animation, secondaryAnimation, child) =>
             _FadeThroughWithBackdrop(
               animation: animation,
               secondaryAnimation: secondaryAnimation,
               backdrop: backdrop,
               child: child,
             ),
       );
}

class _FadeThroughWithBackdrop extends StatelessWidget {
  const _FadeThroughWithBackdrop({
    required this.animation,
    required this.secondaryAnimation,
    required this.backdrop,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Decoration backdrop;
  final Widget child;

  // FadeThroughTransition fades the old page out (first 30%) before the new one
  // fades in, so the window's own white background shows in between. The
  // backdrop is fully in by then.
  static final Animatable<double> _backdropOpacity = CurveTween(
    curve: const Interval(0, 0.3),
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: _backdropOpacity.animate(animation),
          child: DecoratedBox(decoration: backdrop),
        ),
        FadeThroughTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          fillColor: Colors.transparent,
          child: child,
        ),
      ],
    );
  }
}
