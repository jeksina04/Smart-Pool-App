import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/technician_work_orders_model.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

enum WorkOrderStatus {
  open,
  urgent,
  approved,
  done,
}

enum WorkOrderIconType {
  wrench,
  repair,
  warning,
  checkmark,
}

class WorkOrderItemModel {
  final String? id;
  final String title;
  final String subtitle;
  final String? number;
  final String? rawTitle;
  final String? customerName;
  final String? workType;
  final String? scopeOfWork;
  final String? formattedDueDate;
  final String? statusLabel;
  final bool needsQuoteFirst;
  final WorkOrderStatus status;
  final WorkOrderIconType iconType;

  const WorkOrderItemModel({
    this.id,
    required this.title,
    required this.subtitle,
    this.number,
    this.rawTitle,
    this.customerName,
    this.workType,
    this.scopeOfWork,
    this.formattedDueDate,
    this.statusLabel,
    this.needsQuoteFirst = false,
    required this.status,
    required this.iconType,
  });

  factory WorkOrderItemModel.fromApi(TechnicianWorkOrderItem item) {
    final shortCustomer = _shortCustomerName(item.customerName);
    final rawTitle = item.title.trim();
    final fullCustomerLower = item.customerName?.trim().toLowerCase() ?? '';
    final alreadyHasCustomer = (shortCustomer.isNotEmpty &&
            rawTitle.toLowerCase().contains(shortCustomer.toLowerCase())) ||
        (fullCustomerLower.isNotEmpty &&
            rawTitle.toLowerCase().contains(fullCustomerLower));
    final combinedTitle = alreadyHasCustomer
        ? rawTitle
        : [
            if (rawTitle.isNotEmpty) rawTitle,
            if (shortCustomer.isNotEmpty) shortCustomer,
          ].join(' · ');

    final keyLower = (item.status?.key ?? '').trim().toLowerCase();
    final mappedStatus = _statusFromKey(keyLower);
    final iconType = _iconTypeFromStatus(mappedStatus);

    final numberText = item.number.trim();
    final dueLabel = _formatDueDate(
      item.dueDate,
      includeMonthDay: mappedStatus == WorkOrderStatus.done,
    );
    final subtitleParts = <String>[
      if (numberText.isNotEmpty) numberText,
      if (dueLabel != null)
        mappedStatus == WorkOrderStatus.done
            ? 'completed $dueLabel'
            : 'due $dueLabel',
    ];

    return WorkOrderItemModel(
      id: item.id,
      title: combinedTitle.isNotEmpty ? combinedTitle : 'Work order',
      subtitle: subtitleParts.join(' · '),
      number: numberText.isNotEmpty ? numberText : null,
      rawTitle: rawTitle.isNotEmpty ? rawTitle : null,
      customerName: item.customerName?.trim().isNotEmpty == true
          ? item.customerName!.trim()
          : null,
      workType: item.workType?.trim().isNotEmpty == true
          ? item.workType!.trim()
          : null,
      scopeOfWork: item.scopeOfWork?.trim().isNotEmpty == true
          ? item.scopeOfWork!.trim()
          : null,
      formattedDueDate: dueLabel,
      statusLabel: item.status?.label?.trim().isNotEmpty == true
          ? item.status!.label!.trim()
          : null,
      needsQuoteFirst: item.needsQuoteFirst,
      status: mappedStatus,
      iconType: iconType,
    );
  }

  static String _shortCustomerName(String? fullName) {
    final trimmed = fullName?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    final parts =
        trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) return parts.first;
    return '${parts.first[0].toUpperCase()}. ${parts.last}';
  }

  static String? _formatDueDate(
    String? raw, {
    bool includeMonthDay = false,
  }) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return trimmed;
    return DateFormat(includeMonthDay ? 'EEE d MMM' : 'EEE')
        .format(parsed.toLocal());
  }

  static WorkOrderStatus _statusFromKey(String key) {
    if (key.contains('urgent') || key.contains('high')) {
      return WorkOrderStatus.urgent;
    }
    if (key == 'approved') {
      return WorkOrderStatus.approved;
    }
    if (key == 'done' || key == 'completed' || key == 'closed') {
      return WorkOrderStatus.done;
    }
    return WorkOrderStatus.open;
  }

  static WorkOrderIconType _iconTypeFromStatus(WorkOrderStatus status) {
    switch (status) {
      case WorkOrderStatus.urgent:
        return WorkOrderIconType.warning;
      case WorkOrderStatus.done:
        return WorkOrderIconType.checkmark;
      case WorkOrderStatus.open:
      case WorkOrderStatus.approved:
        return WorkOrderIconType.repair;
    }
  }
}

/// A single row within the work orders card list
class WorkOrderItemRow extends StatelessWidget {
  final WorkOrderItemModel item;
  final VoidCallback? onTap;

  const WorkOrderItemRow({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// Leading icon in rounded square container
            _buildIcon(),
            14.horizontalSpace,

            /// Title + Subtitle details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  if (item.subtitle.isNotEmpty) ...[
                    4.verticalSpace,
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textGrey,
                        height: 1.3,
                      ),
                    ),
                  ],
                  if (item.needsQuoteFirst) ...[
                    2.verticalSpace,
                    Text(
                      'quote first',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFC07000),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            8.horizontalSpace,

            /// Status badge pill
            _buildStatusBadge(),
            10.horizontalSpace,

            /// Chevron right
            Icon(
              Icons.chevron_right_rounded,
              size: 20.w,
              color: const Color(0xFF9AA5B5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: 44.w,
      height: 44.w,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FE),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Center(
        child: item.iconType == WorkOrderIconType.checkmark
            ? SvgPicture.asset(
                AppAssets.icCheck,
                width: 20.w,
                height: 20.w,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF1668D6),
                  BlendMode.srcIn,
                ),
              )
            : item.iconType == WorkOrderIconType.warning
                ? Icon(
                    Icons.warning_amber_rounded,
                    size: 22.w,
                    color: AppColors.primaryBlue,
                  )
                : SvgPicture.asset(
                    AppAssets.icRepair,
                    width: 20.w,
                    height: 20.w,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF1668D6),
                      BlendMode.srcIn,
                    ),
                  ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    String fallbackText;
    Color bgColor;
    Color textColor;

    switch (item.status) {
      case WorkOrderStatus.open:
        fallbackText = 'Open';
        bgColor = const Color(0xFFE8F1FE);
        textColor = AppColors.primaryBlue;
        break;
      case WorkOrderStatus.urgent:
        fallbackText = 'Urgent';
        bgColor = const Color(0xFFFFECEB);
        textColor = const Color(0xFFD32F2F);
        break;
      case WorkOrderStatus.approved:
        fallbackText = 'Approved';
        bgColor = const Color(0xFFE6F7EF);
        textColor = const Color(0xFF157A4C);
        break;
      case WorkOrderStatus.done:
        fallbackText = 'Done';
        bgColor = const Color(0xFFE4F6ED);
        textColor = const Color(0xFF1B8755);
        break;
    }

    final text = (item.statusLabel != null && item.statusLabel!.isNotEmpty)
        ? item.statusLabel!
        : fallbackText;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
