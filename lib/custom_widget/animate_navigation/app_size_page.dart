import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'constant/app_motion.dart';
/// Reveals the new page by growing it along one [axis] over the old page,
/// like a curtain opening.
///
/// [axisAlignment] is the edge it grows from: -1 is the top (vertical) or
/// start (horizontal), 0 is the center, 1 is the bottom or end. Start and end
/// follow the text direction.
class AppSizePage extends CustomTransitionPage<void> {
  AppSizePage({
    required super.child,
    Axis axis = Axis.vertical,
    double axisAlignment = -1,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: AppMotion.medium,
         reverseTransitionDuration: AppMotion.medium,
         transitionsBuilder: (context, animation, secondaryAnimation, child) =>
             _SizeReveal(
               animation: animation,
               axis: axis,
               axisAlignment: axisAlignment,
               child: child,
             ),
       );
}

class _SizeReveal extends StatelessWidget {
  const _SizeReveal({
    required this.animation,
    required this.axis,
    required this.axisAlignment,
    required this.child,
  });

  final Animation<double> animation;
  final Axis axis;
  final double axisAlignment;
  final Widget child;

  static final Animatable<double> _curve = CurveTween(
    curve: AppMotion.emphasized,
  );

  @override
  Widget build(BuildContext context) {
    // A page gets tight full-screen constraints, which leave SizeTransition no
    // room to shrink. The outer Align loosens them and pins the growing box to
    // the chosen edge; SizedBox.expand keeps the page itself full size while
    // SizeTransition clips it.
    return Align(
      alignment: axis == Axis.vertical
          ? AlignmentDirectional(0, axisAlignment)
          : AlignmentDirectional(axisAlignment, 0),
      child: SizeTransition(
        sizeFactor: _curve.animate(animation),
        axis: axis,
        axisAlignment: axisAlignment,
        child: SizedBox.expand(child: child),
      ),
    );
  }
}
