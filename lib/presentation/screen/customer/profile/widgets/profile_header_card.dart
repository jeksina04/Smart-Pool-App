import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../../data/api/api_constants.dart';
import '../../../../../data/storage/storage.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ProfileHeaderCard extends StatelessWidget {
  final String name;
  final String address;
  final String plan;
  final String? avatarUrl;
  final VoidCallback? onEditTap;

  const ProfileHeaderCard({
    super.key,
    required this.name,
    required this.address,
    required this.plan,
    this.avatarUrl,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final token = GetIt.I.get<StorageService>().authToken;

    String cleanAvatarUrl = '';
    if (avatarUrl != null && avatarUrl!.trim().isNotEmpty) {
      final raw = avatarUrl!.trim();
      if (raw.startsWith('http://') || raw.startsWith('https://')) {
        cleanAvatarUrl = raw;
      } else {
        cleanAvatarUrl = '$baseUrl${raw.startsWith('/') ? '' : '/'}$raw';
      }
    }

    final bool isSvg = cleanAvatarUrl.toLowerCase().endsWith('.svg') ||
        cleanAvatarUrl.toLowerCase().contains('.svg?');

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          /// User Avatar Placeholder
          Container(
            width: 52.w,
            height: 52.w,
            decoration: const BoxDecoration(
              color: AppColors.infoBannerBg,
              shape: BoxShape.circle,
            ),
            child: cleanAvatarUrl.isNotEmpty
                ? ClipOval(
              child: isSvg
                  ? SvgPicture.network(
                cleanAvatarUrl,
                headers: token.isNotEmpty ? {'Authorization': 'Bearer $token'} : null,
                width: 52.w,
                height: 52.w,
                fit: BoxFit.cover,
                placeholderBuilder: (_) => _buildPlaceholder(),
              )
                  : Image.network(
                cleanAvatarUrl,
                headers: token.isNotEmpty ? {'Authorization': 'Bearer $token'} : null,
                width: 52.w,
                height: 52.w,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              ),
            )
                : _buildPlaceholder(),
          ),
          16.horizontalSpace,

          /// Identity Text Details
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
                    if (address.isNotEmpty)
                      Text(address, style: AppTypography.infoLabel),
                    if (address.isNotEmpty && plan.isNotEmpty)
                      Text('·', style: AppTypography.infoLabel),
                    if (plan.isNotEmpty)
                      Text(plan, style: AppTypography.infoLabel),
                  ],
                ),
              ],
            ),
          ),

          /// Edit Profile Button
          GestureDetector(
            onTap: onEditTap,
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  )
                ],
              ),
              child: SvgPicture.asset(AppAssets.icEdit),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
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