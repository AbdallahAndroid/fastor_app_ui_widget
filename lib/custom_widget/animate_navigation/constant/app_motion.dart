import 'package:flutter/material.dart';

abstract class AppMotion {
  // Durations
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration short = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration long = Duration(milliseconds: 450);

  // Curves
  static const Curve standard = Curves.easeInOutCubic;
  static const Curve emphasized = Curves.fastOutSlowIn;
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
}
