import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../domain/model/customer_model/support_report_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class WhatIsItAboutSection extends StatelessWidget {
  final int selectedIndex;
  final List<SupportTopicModel> topics;
  final ValueChanged<int> onTopicSelected;

  const WhatIsItAboutSection({
    super.key,
    required this.selectedIndex,
    required this.topics,
    required this.onTopicSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (topics.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(topics.length, (index) {
          final isSelected = selectedIndex == index;
          final topic = topics[index];

          return Padding(
            padding: EdgeInsets.only(
              right: index == topics.length - 1 ? 0 : 8.w,
            ),
            child: GestureDetector(
              onTap: () => onTopicSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.phStatusBg : AppColors.newUserMetricPlaceholder,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  topic.label ?? context.getString('category_something_else'),
                  maxLines: 1,
                  softWrap: false,
                  style: AppTypography.badgeText.copyWith(
                    color: isSelected ? null : AppColors.textGrey,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}