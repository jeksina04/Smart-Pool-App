import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../data/api/api_constants.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class CompanyListItem extends StatelessWidget {
  final String id;
  final String name;
  final String initials;
  final String? logoUrl;
  final String subtitle;
  final Color brandColor;
  final bool isSelected;
  final Function(String) onTap;

  const CompanyListItem({
    super.key,
    required this.id,
    required this.name,
    required this.initials,
    this.logoUrl,
    required this.subtitle,
    this.brandColor = AppColors.primaryBlue,
    required this.isSelected,
    required this.onTap,
  });

  String _getFullLogoUrl(String? logo) {
    if (logo == null || logo.isEmpty) return '';
    if (logo.startsWith('http://') || logo.startsWith('https://')) return logo;
    return '$baseUrl${logo.startsWith('/') ? '' : '/'}$logo';
  }

  @override
  Widget build(BuildContext context) {
    final fullLogoUrl = _getFullLogoUrl(logoUrl);

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      onTap: () => onTap(id),
      leading: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: brandColor,
          borderRadius: BorderRadius.circular(11.r),
        ),
        alignment: Alignment.center,
        child: fullLogoUrl.isNotEmpty
            ? ClipRRect(
          borderRadius: BorderRadius.circular(11.r),
          child: Image.network(
            fullLogoUrl,
            width: 40.w,
            height: 40.w,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildInitials(),
          ),
        )
            : _buildInitials(),
      ),
      title: Text(name, style: AppTypography.sectionHeader),
      subtitle: subtitle.isNotEmpty
          ? Text(
        subtitle,
        style: AppTypography.cardTitle,
      )
          : null,
      trailing: isSelected
          ? Container(
        padding: EdgeInsets.all(8.w),
        decoration: const BoxDecoration(
          color: AppColors.statusGreen,
          shape: BoxShape.circle,
        ),
        child: SvgPicture.asset(
          AppAssets.icCheck,
          width: 14.w,
          colorFilter: ColorFilter.mode(
            AppColors.white,
            BlendMode.srcIn,
          ),
        ),
      )
          : SvgPicture.asset(
        AppAssets.icChevronRight,
        colorFilter: const ColorFilter.mode(
          AppColors.textGrey,
          BlendMode.srcIn
        ),
      ),
    );
  }

  Widget _buildInitials() {
    return Text(
      initials,
      style: AppTypography.signInButton.copyWith(fontSize: 13.sp),
    );
  }
}