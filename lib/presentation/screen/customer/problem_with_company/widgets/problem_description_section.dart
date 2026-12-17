import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ProblemDescriptionSection extends StatelessWidget {
  final TextEditingController controller;

  const ProblemDescriptionSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.getString('what_happened'), style: AppTypography.inputLabel),
        8.verticalSpace,
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: TextField(
            controller: controller,
            maxLines: 3,
            style: AppTypography.inputText,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: context.getString('what_happened_hint'),
              hintStyle: AppTypography.notesHint,
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}