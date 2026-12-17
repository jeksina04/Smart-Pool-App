import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class PoolMetricsList extends StatelessWidget {
  final String equipmentScore;
  final String chemistryScore;
  final String cleanlinessScore;

  const PoolMetricsList({
    super.key,
    required this.equipmentScore,
    required this.chemistryScore,
    required this.cleanlinessScore,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          // --> Replace with actual pool metrics
          _buildRow(context,
              title: context.getString('equipment'), value: equipmentScore),
          _buildRow(context,
              title: context.getString('chemistry'), value: chemistryScore),
          _buildRow(context,
              title: context.getString('cleanliness'),
              value: cleanlinessScore,
              isLast: true),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required String title,
    required String value,
    bool isLast = false,
  }) {
    return Column(children: [
      ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        title: Text(title, style: AppTypography.sectionHeader),
        trailing: Text(
          value,
          style: AppTypography.poolHealthScore,
        ),
      ),
      if (!isLast)
        const Divider(
          height: 1,
          color: AppColors.dividerColor,
        ),
    ]);
  }
}
