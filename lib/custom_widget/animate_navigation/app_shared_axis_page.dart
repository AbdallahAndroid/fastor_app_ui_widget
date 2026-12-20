import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'constant/app_motion.dart';
/// Material shared-axis transition: the old page moves out and fades, then
/// the new page moves in along the same axis ([type]: horizontal, vertical or
/// scaled).
///
/// With a [backdrop], the gap between the two pages shows the backdrop
/// instead of the theme's canvas color, as in AppFadeThroughPage.
class AppSharedAxisPage extends CustomTransitionPage<void> {
  AppSharedAxisPage({
    required super.child,
    SharedAxisTransitionType type = SharedAxisTransitionType.horizontal,
    Decoration? backdrop,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: AppMotion.medium,
         reverseTransitionDuration: AppMotion.medium,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           if (backdrop == null) {
             return SharedAxisTransition(
               animation: animation,
               secondaryAnimation: secondaryAnimation,
               transitionType: type,
               child: child,
             );
           }
           return Stack(
             fit: StackFit.expand,
             children: [
               FadeTransition(
                 opacity: _backdropOpacity.animate(animation),
                 child: DecoratedBox(decoration: backdrop),
               ),
               SharedAxisTransition(
                 animation: animation,
                 secondaryAnimation: secondaryAnimation,
                 transitionType: type,
                 fillColor: Colors.transparent,
                 child: child,
               ),
             ],
           );
         },
       );

  // The old page fades out in the first 30%, so the backdrop is fully in by
  // then.
  static final Animatable<double> _backdropOpacity = CurveTween(
    curve: const Interval(0, 0.3),
  );
}
