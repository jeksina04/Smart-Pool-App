import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../data/api/api_constants.dart';
import '../../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class TechnicianInfoCard extends StatelessWidget {
  final VisitDetailData? data;

  const TechnicianInfoCard({super.key, this.data});

  String _getInitials(String name) {
    if (name.trim().isEmpty) return 'CP';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Widget _buildInitialsBadge(String companyName) {
    return Center(
      child: Text(
        _getInitials(companyName),
        style: AppTypography.priceText.copyWith(color: AppColors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final companyName = data?.company?.name ?? '';
    final techName = data?.technicianName != null && data!.technicianName!.isNotEmpty
        ? '${data!.technicianName} · technician'
        : '';
    final vehicleText = data?.vehicle?.displayText ?? '';
    final logoUrl = data?.company?.logoUrl;

    String fullLogoUrl = '';
    if (logoUrl != null && logoUrl.trim().isNotEmpty) {
      final raw = logoUrl.trim();
      if (raw.startsWith('http://') || raw.startsWith('https://')) {
        fullLogoUrl = raw;
      } else {
        fullLogoUrl = '$baseUrl${raw.startsWith('/') ? '' : '/'}$raw';
      }
    }

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            height: 36.w,
            width: 36.w,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: fullLogoUrl.isNotEmpty
                ? ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.network(
                fullLogoUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildInitialsBadge(companyName),
              ),
            )
                : _buildInitialsBadge(companyName),
          ),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(companyName, style: AppTypography.skipButton),
                if (techName.isNotEmpty) Text(techName, style: AppTypography.infoLabel),
                if (vehicleText.isNotEmpty) Text(vehicleText, style: AppTypography.infoLabel),
              ],
            ),
          ),
          SvgPicture.asset(AppAssets.icChevronRight),
        ],
      ),
    );
  }
}

/*import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class TechnicianInfoCard extends StatelessWidget {
  final VisitDetailData? data;

  const TechnicianInfoCard({super.key, this.data});

  @override
  Widget build(BuildContext context) {
    final companyName = data?.company?.name ?? '';
    final techName = data?.technicianName != null ? '${data!.technicianName} · technician' : '';
    final vehicleText = data?.vehicle?.displayText ?? '';

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            height: 36.w,
            width: 36.w,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(10.r),
            ),
            // TODO: Replace wit actual logo or company initials
            child: Center(
              child: Text("CP", style: AppTypography.priceText.copyWith(color: AppColors.white)),
            ),
          ),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(companyName, style: AppTypography.skipButton),
                if (techName.isNotEmpty) Text(techName, style: AppTypography.infoLabel),
                if (vehicleText.isNotEmpty) Text(vehicleText, style: AppTypography.infoLabel),
              ],
            ),
          ),
          SvgPicture.asset(AppAssets.icChevronRight),
        ],
      ),
    );
  }
}*/