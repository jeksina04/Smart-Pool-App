import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class TasksCompletedCard extends StatelessWidget {
  final VisitTasksData? tasks;

  const TasksCompletedCard({super.key, this.tasks});

  @override
  Widget build(BuildContext context) {
    if (tasks == null) return const SizedBox.shrink();

    final countText = tasks!.countText;
    final summary = tasks!.summaryText;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.getString('tasks_completed'), style: AppTypography.companyNameText),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.phStatusBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(countText, style: AppTypography.badgeText),
              ),
            ],
          ),
          if (summary.isNotEmpty) ...[
            8.verticalSpace,
            Text(summary, style: AppTypography.infoLabel),
          ],
        ],
      ),
    );
  }
}