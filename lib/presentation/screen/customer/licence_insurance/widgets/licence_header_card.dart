import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class LicenceHeaderCard extends StatelessWidget {
  final String licenceNumber;
  final String licenceType;
  final String companyName;
  final String issuedBy;
  final String expiresDate;
  final String status;
  final bool isExpired;

  const LicenceHeaderCard({
    super.key,
    required this.licenceNumber,
    required this.licenceType,
    required this.companyName,
    required this.issuedBy,
    required this.expiresDate,
    required this.status,
    this.isExpired = false,
  });

  @override
  Widget build(BuildContext context) {
    final statusText = status.isNotEmpty
        ? '${status[0].toUpperCase()}${status.substring(1)}'
        : context.getString('current_status');

    return Container(
      padding: EdgeInsets.all(20.w),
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
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColors.infoBannerBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: SvgPicture.asset(AppAssets.icLicense,),
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      licenceNumber.isNotEmpty && licenceNumber != 'No licence on file'
                          ? context.getString('licence_label', {'number': licenceNumber})
                          : 'No licence on file',
                      style: AppTypography.sectionHeader,
                    ),
                    if (licenceType.isNotEmpty || companyName.isNotEmpty)
                      Text(
                        licenceType.isNotEmpty
                            ? "$licenceType · $companyName"
                            : companyName,
                        style: AppTypography.infoLabel,
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: isExpired || status.toLowerCase() == 'expired'
                      ? AppColors.notificationRed.withOpacity(0.1)
                      : AppColors.phStatusBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  statusText,
                  style: AppTypography.badgeText.copyWith(
                    color: isExpired || status.toLowerCase() == 'expired'
                        ? AppColors.notificationAlertText
                        : AppColors.inRangeGreen,
                  ),
                ),
              ),
            ],
          ),
          8.verticalSpace,
          const Divider(height: 1, color: AppColors.dividerColor),
          8.verticalSpace,
          if (issuedBy.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.getString('issued_by'),
                  style: AppTypography.infoLabel,
                ),
                Text(
                  issuedBy,
                  style: AppTypography.skipButton,
                ),
              ],
            ),
            8.verticalSpace,
          ],
          if (expiresDate.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.getString('expires'),
                  style: AppTypography.infoLabel,
                ),
                Text(
                  expiresDate,
                  style: AppTypography.skipButton,
                ),
              ],
            ),
        ],
      ),
    );
  }
}