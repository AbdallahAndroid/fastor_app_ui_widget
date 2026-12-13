
import 'package:fastor_app_ui_widget/custom_widget/progress_view/progress_circle_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/select/dropdown_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/select/widget/previous_selected.dart';
import 'package:flutter/material.dart';

extension ProgressDropdown on DropdownAppState {

  Widget progressWidget(){
    // return  progressCircle();
    return Container(
      width: widget.width,
      height: widget.height_frame,
      decoration: widget.decorationProgressView??widget.decorationOutlineDropdown,
      // child: _stackTextAndProgressIcon(),
      child: progressIcon(),
      alignment: Alignment.center,
    );
  }


  Widget progressIcon(){
    var prog = ProgressCircleApp(size: widget.sizeProgress, color: widget.colorProgress);
    return SizedBox( width: widget.sizeProgress! * 2, child: prog );
  }


}