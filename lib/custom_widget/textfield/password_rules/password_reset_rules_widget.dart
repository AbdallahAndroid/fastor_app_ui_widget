import 'package:fastor_app_ui_widget/core/lang/lang_app.dart';
import 'package:fastor_app_ui_widget/core/resource/app_dimension.dart';
import 'package:fastor_app_ui_widget/core/resource/color_project.dart';
import 'package:fastor_app_ui_widget/core/theme/app_text_styles.dart';
import 'package:fastor_app_ui_widget/core/utils/figma/figma.dart';
import 'package:flutter/material.dart';

class PasswordResetRulesWidget extends StatelessWidget {
  const PasswordResetRulesWidget({
    super.key,
    required this.password,
    required this.isDifferentFromOld,
  });

  final String password;
  final bool isDifferentFromOld;

  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);
  static final RegExp _digit = RegExp(r'\d');

  @override
  Widget build(BuildContext context) {
    final hasLetterAndDigit =
        _letter.hasMatch(password) && _digit.hasMatch(password);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RuleRow(
          label: 'At least 8 characters'.tr(),
          isMet: password.length >= 8,
        ),
        SizedBox(height: 8.h),
        _RuleRow(label: 'Letters and numbers'.tr(), isMet: hasLetterAndDigit),
        SizedBox(height: 8.h),
        _RuleRow(
          label: 'Different from the old password'.tr(),
          isMet: isDifferentFromOld,
        ),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.label, required this.isMet});

  final String label;
  final bool isMet;

  @override
  Widget build(BuildContext context) {
    final color = isMet ? AppColors.success : AppColors.inkSecondary;

    return Row(
      children: [
        Icon(
          isMet ? Icons.check_circle_outline : Icons.highlight_off,
          size: AppDimension.textFieldIconWidth,
          color: color,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
