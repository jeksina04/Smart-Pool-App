import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../domain/model/customer_model/customer_pools_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class EquipmentListCard extends StatelessWidget {
  final List<EquipmentItemModel> equipmentList;

  const EquipmentListCard({super.key, this.equipmentList = const []});

  @override
  Widget build(BuildContext context) {
    if (equipmentList.isEmpty) {
      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Center(
          child: Text(
            'No equipment registered',
            style: AppTypography.cardTitle,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: List.generate(equipmentList.length, (index) {
          final item = equipmentList[index];
          final isLast = index == equipmentList.length - 1;

          return Column(
            children: [
              _EquipmentItem(item: item),
              if (!isLast) const Divider(height: 1, color: AppColors.cardBorder),
            ],
          );
        }),
      ),
    );
  }
}

class _EquipmentItem extends StatelessWidget {
  final EquipmentItemModel item;

  const _EquipmentItem({required this.item});

  String _formatType(String? raw) {
    if (raw == null || raw.isEmpty) return 'Equipment';
    return '${raw[0].toUpperCase()}${raw.substring(1).toLowerCase()}';
  }

  String _getYear(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    try {
      return DateTime.parse(isoDate).year.toString();
    } catch (_) {
      return '';
    }
  }

  String _buildDescription() {
    final parts = <String>[];
    final brandModel = [
      if (item.brand != null && item.brand!.isNotEmpty) item.brand!,
      if (item.modelName != null && item.modelName!.isNotEmpty) item.modelName!,
    ].join(' ');

    if (brandModel.isNotEmpty) parts.add(brandModel);

    final installedYear = _getYear(item.installedDate);
    final warrantyYear = _getYear(item.warrantyExpiryDate);

    if (installedYear.isNotEmpty) {
      parts.add('fitted $installedYear');
    } else if (warrantyYear.isNotEmpty) {
      parts.add('warranty to $warrantyYear');
    }

    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final title = _formatType(item.type);
    final description = _buildDescription();
    final isOk = item.isOk;
    final statusText = isOk ? 'OK' : 'Watch';
    final statusColor = isOk ? AppColors.inRangeGreen : AppColors.statusHighText;
    final statusBg = isOk ? AppColors.phStatusBg : AppColors.statusHighBg;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColors.recurringQuoteBg,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: SvgPicture.asset(
              AppAssets.icWrench,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.sectionHeader),
                2.verticalSpace,
                Text(description, style: AppTypography.cardTitle),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              statusText,
              style: AppTypography.badgeText.copyWith(color: statusColor),
            ),
          ),
          8.horizontalSpace,
          SvgPicture.asset(AppAssets.icChevronRight),
        ],
      ),
    );
  }
}