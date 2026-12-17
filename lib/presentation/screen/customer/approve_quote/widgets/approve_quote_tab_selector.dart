import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/quote_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ApproveQuoteTabSelector extends StatelessWidget {
  final List<QuoteModel> quotes;
  final int selectedIndex;
  final Function(int) onTabChanged;

  const ApproveQuoteTabSelector({
    super.key,
    required this.quotes,
    required this.selectedIndex,
    required this.onTabChanged
  });

  @override
  Widget build(BuildContext context) {
    if (quotes.length <= 1) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2))]
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: List.generate(quotes.length, (index) {
          final item = quotes[index];
          return _buildTab(
            index,
            item.title ??
                context.getString('quote_number_format', {
                  'number': '${index + 1}',
                }),
          );
        }),
      ),
    );
  }

  Widget _buildTab(int index, String title) {
    bool isSelected = selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTabChanged(index),
        child: Container(
          height: 44.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: isSelected
                  ? AppTypography.approveQuoteSelectedTab
                  : AppTypography.approveQuoteUnselectedTab,
            ),
          ),
        ),
      ),
    );
  }
}