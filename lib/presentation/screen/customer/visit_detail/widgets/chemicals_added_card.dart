import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ChemicalsAddedCard extends StatelessWidget {
  final List<VisitChemicalItem> chemicals;

  const ChemicalsAddedCard({super.key, required this.chemicals});

  @override
  Widget build(BuildContext context) {
    if (chemicals.isEmpty) return const SizedBox.shrink();

    final textStr = chemicals.map((c) => c.displayText).join(' · ');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.getString('chemicals_added'), style: AppTypography.companyNameText),
          8.verticalSpace,
          Text(textStr, style: AppTypography.infoLabel),
        ],
      ),
    );
  }
}