import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class UserDetailCard extends StatelessWidget {
  final String name;
  final String email;
  final String phoneNumber;
  final String? avatarUrl;
  final VoidCallback? onTap;

  const UserDetailCard({
    super.key,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.avatarUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                // User Avatar
                Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: const BoxDecoration(
                    color: AppColors.infoBannerBg,
                    shape: BoxShape.circle,
                  ),
                  child: avatarUrl != null && avatarUrl!.isNotEmpty
                      ? ClipOval(
                    child: Image.network(
                      avatarUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildAvatarPlaceholder(),
                    ),
                  )
                      : _buildAvatarPlaceholder(),
                ),
                16.horizontalSpace,

                // Identity Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppTypography.userNameText),
                      4.verticalSpace,
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6.w,
                        children: [
                          Text(email, style: AppTypography.infoLabel),
                          if (email.isNotEmpty && phoneNumber.isNotEmpty)
                            Text('·', style: AppTypography.infoLabel),
                          Text(phoneNumber, style: AppTypography.infoLabel),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarPlaceholder() {
    return Center(
      child: SvgPicture.asset(
        AppAssets.icNavProfile,
        colorFilter: const ColorFilter.mode(AppColors.primaryBlue, BlendMode.srcIn),
        width: 26.w,
        height: 26.w,
      ),
    );
  }
}