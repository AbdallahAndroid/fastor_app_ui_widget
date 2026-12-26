import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:fastor_app_ui_widget/custom_widget/chips/chips_item.dart';
import 'package:flutter/material.dart';


class ChipsTapBar<T> extends StatelessWidget {
  const ChipsTapBar({
    super.key,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> items;
  final T selected;
  final String Function(T item) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in items)
            Padding(
              padding: EdgeInsetsDirectional.only(end: 8.w),
              child: ChipsItem(
                label: labelOf(item),
                count: null,
                isSelected: item == selected,
                onTap: () => onSelected(item),
              ),
            ),
        ],
      ),
    );
  }
}
