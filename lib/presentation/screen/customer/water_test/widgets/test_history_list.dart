import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/customer_model/water_test_history_model.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';

class TestHistoryList extends StatelessWidget {
  final List<WaterTestHistoryItem> historyList;
  const TestHistoryList({super.key, required this.historyList});

  @override
  Widget build(BuildContext context) {
    if (historyList.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 12.h),
          child: Text(context.getString('test_history'),
              style: AppTypography.quickActionsHeading),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Column(
            children: List.generate(historyList.length, (index) {
              final item = historyList[index];
              return _buildItem(
                context,
                item,
                isLast: index == historyList.length - 1,
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildItem(BuildContext context, WaterTestHistoryItem item, {bool isLast = false}) {

    final bool isNormal = item.isNormal;
    String statusLabel = context.getString('normal');

    if (!isNormal && item.outOfRange != null && item.outOfRange!.isNotEmpty) {
      final param = item.outOfRange!.first.replaceAll('_', ' ');
      statusLabel = context.getString('param_high', {'param': param});
    }
    
    final Color bgColor = isNormal ? AppColors.statusGreenBg : AppColors.statusHighBg;

    final Color textColor = isNormal ? AppColors.inRangeGreen : AppColors.statusHighText;

    String formattedDate = item.date ?? '';
    try {
      if (item.date != null) {
        final parsed = DateTime.parse(item.date!);
        formattedDate = DateFormat('dd MMM yyyy').format(parsed);
      }
    } catch (_) {}

    return Column(children: [
      ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        title: Text(formattedDate, style: AppTypography.sectionHeader),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(statusLabel,
                  style: AppTypography.badgeText.copyWith(color: textColor)),
            ),
            12.horizontalSpace,
            SvgPicture.asset(AppAssets.icChevronRight),
          ],
        ),
        onTap: () {
          Navigator.pushNamed(
            context,
            Routes.visitDetail,
            arguments: {
              'visitId': item.visitId,
              'date': formattedDate,
              'desc': "Water Test Visit",
              'isRepair': false,
            },
          );
        },
      ),
      if (!isLast)
        const Divider(
          height: 1,
          color: AppColors.dividerColor,
        ),
    ]);
  }
}
