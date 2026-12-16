import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/model/technician_profile_model.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// Top header banner showing the Smart Pool logo, brand title, close button,
/// and the technician's profile summary.
class TechnicianMenuHeader extends StatelessWidget {
  final String name;
  final String roleWithId;
  final String? avatarUrl;
  final String? initials;
  final VoidCallback? onClose;

  const TechnicianMenuHeader({
    super.key,
    this.name = 'Technician',
    this.roleWithId = '',
    this.avatarUrl,
    this.initials,
    this.onClose,
  });

  Widget _buildFallbackAvatar() {
    final trimmedInitials = initials?.trim() ?? '';
    final resolvedInitials = trimmedInitials.isNotEmpty
        ? trimmedInitials
        : TechnicianProfileData.initialsFromName(name);
    if (resolvedInitials.isNotEmpty) {
      return Center(
        child: Text(
          resolvedInitials,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      );
    }
    return Center(
      child: SvgPicture.asset(
        AppAssets.icProfile,
        width: 24.w,
        height: 24.w,
        colorFilter: const ColorFilter.mode(
          AppColors.white,
          BlendMode.srcIn,
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final resolvedUrl = TechnicianProfileData.resolveAvatarUrl(avatarUrl);
    if (resolvedUrl != null && resolvedUrl.isNotEmpty) {
      String token = '';
      if (GetIt.I.isRegistered<StorageService>()) {
        token = GetIt.I.get<StorageService>().authToken;
      }
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildFallbackAvatar(),
          ClipOval(
            child: Image.network(
              resolvedUrl,
              key: ValueKey<String>(resolvedUrl),
              width: 48.w,
              height: 48.w,
              fit: BoxFit.cover,
              headers:
                  token.isNotEmpty ? {'Authorization': 'Bearer $token'} : null,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ],
      );
    }
    return _buildFallbackAvatar();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final trimmedRole = roleWithId.trim();

    return Container(
      width: double.infinity,
      color: AppColors.primaryBlue,
      padding: EdgeInsets.fromLTRB(16.w, topPadding + 10.h, 16.w, 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Top Row: SP Logo + SMART POOL Title + Close button
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(5.r),
                child: SvgPicture.asset(
                  AppAssets.icSpLogo,
                  width: 24.w,
                  height: 24.w,
                ),
              ),
              8.horizontalSpace,
              Text(
                'SMART POOL',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.white,
                ),
              ),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (onClose != null) {
                    onClose!();
                  } else {
                    final scaffold = Scaffold.maybeOf(context);
                    if (scaffold?.isDrawerOpen ?? false) {
                      scaffold?.closeDrawer();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  }
                },
                child: Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: 18.w,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          16.verticalSpace,

          /// User Profile Row: Avatar + Name + Role/ID
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildAvatar(),
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                    if (trimmedRole.isNotEmpty) ...[
                      2.verticalSpace,
                      Text(
                        trimmedRole,
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
