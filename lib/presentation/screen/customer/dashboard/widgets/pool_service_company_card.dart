import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../data/api/api_constants.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class PoolServiceCompanyCard extends StatelessWidget {
  final String? companyName;
  final String? logoUrl;
  final bool showSwitch;
  final VoidCallback? onTap;
  final VoidCallback? onSwitchTap;

  const PoolServiceCompanyCard({
    super.key,
    this.companyName,
    this.logoUrl,
    this.showSwitch = false,
    this.onTap,
    this.onSwitchTap,
  });

  String _getFullLogoUrl(String? logo) {
    if (logo == null || logo.isEmpty) return '';
    if (logo.startsWith('http://') || logo.startsWith('https://')) return logo;
    return '$baseUrl${logo.startsWith('/') ? '' : '/'}$logo';
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return 'CP';
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].length >= 2) {
      return parts[0].substring(0, 2).toUpperCase();
    }
    return 'CP';
  }

  @override
  Widget build(BuildContext context) {
    final name = companyName ?? 'NSP Pool & Spa Services';
    final fullLogoUrl = _getFullLogoUrl(logoUrl);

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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: [
                /// Company icon
                Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  alignment: Alignment.center,
                  child: fullLogoUrl.isNotEmpty
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(14.r),
                    child: Image.network(
                      fullLogoUrl,
                      width: 44.w,
                      height: 44.w,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildInitials(name),
                    ),
                  )
                      : _buildInitials(name),
                ),

                16.horizontalSpace,

                /// Service name and header
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.getString('pool_service_company'),
                        style: AppTypography.cardTitle,),
                      Text(
                        name,
                        style: AppTypography.companyNameText,
                      ),
                    ],
                  ),
                ),

                16.horizontalSpace,

                /// Show "Switch →" button ONLY when showSwitch is true (multiple options available)
                if (showSwitch) ...[
                  GestureDetector(
                    onTap: onSwitchTap ?? onTap,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.getString('switch'),
                          style: AppTypography.cardLabel.copyWith(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        8.horizontalSpace,
                        SvgPicture.asset(AppAssets.icChevronRight),
                      ],
                    ),
                  ),
                ] else ...[
                  SvgPicture.asset(AppAssets.icChevronRight),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitials(String name) {
    return Center(
      child: Text(
        _getInitials(name),
        style: TextStyle(
          color: AppColors.white,
          fontSize: 17.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}