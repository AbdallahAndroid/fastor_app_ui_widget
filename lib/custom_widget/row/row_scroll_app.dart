import 'package:fastor_app_ui_widget/custom_widget/listview/list_view_app.dart';
import 'package:flutter/material.dart';


class RowScrollApp extends StatelessWidget {
  List<Widget> children;

  RowScrollApp({required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        physics: ClampingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: children));
  }
}


// class RowScrollApp extends StatelessWidget {
//
//   List<Widget> children;
//
//   RowScrollApp( {required this.children});
//
//   @override
//   Widget build(BuildContext context) {
//     return ListViewApp.t(context: context, children: children, axis: Axis.horizontal);
//   }
// }