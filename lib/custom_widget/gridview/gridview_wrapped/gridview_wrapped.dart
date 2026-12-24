import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:flutter/material.dart';

class GridViewWrapped extends StatelessWidget {
  final List<Widget> children;
  final double marginHorizontal;
  final double marginVertical;
  final WrapAlignment mainAlignment;

  const GridViewWrapped({
    super.key,
    required this.children,
    this.marginHorizontal = 12,
    this.marginVertical = 12,
    this.mainAlignment = WrapAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    // Wrap shrinks to its widest line, which leaves mainAlignment no room to act.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: marginHorizontal.w,
        runSpacing: marginVertical.h,
        alignment: mainAlignment,
        children: children,
      ),
    );
  }
}
