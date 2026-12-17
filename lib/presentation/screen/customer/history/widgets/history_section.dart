import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/customer_history_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import 'history_card_item.dart';

class HistorySection extends StatelessWidget {
  final String header;
  final List<CustomerHistoryItem> items;
  final VoidCallback? onRefresh;

  const HistorySection({
    super.key,
    required this.header,
    required this.items,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Text(
            header,
            style: AppTypography.quickActionsHeading,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 8,
                offset: Offset(0, 2),
              )
            ],
          ),
          child: Column(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final dateStr = _formatDate(item.completedAt);
              final descStr = item.formattedDescription;

              return Column(
                children: [
                  HistoryCardItem(
                    item: item,
                    date: dateStr,
                    description: descStr,
                    onRefresh: onRefresh,
                  ),
                  if (index != items.length - 1)
                    const Divider(height: 1, color: AppColors.dividerColor),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(rawDate).toLocal();
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final day = dt.day.toString().padLeft(2, '0');
      final month = months[dt.month - 1];
      final year = dt.year;
      return '$day $month $year';
    } catch (_) {
      return rawDate;
    }
  }
}