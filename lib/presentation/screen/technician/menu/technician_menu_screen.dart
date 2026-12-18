import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/model/technician_profile_model.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

import 'widgets/technician_logout_button.dart';
import 'widgets/technician_menu_header.dart';
import 'widgets/technician_menu_item.dart';

/// Technician Drawer / Menu content
/// Can be used both as a standard Drawer widget or as a standalone screen/modal.
class TechnicianMenuScreen extends StatelessWidget {
  final VoidCallback? onClose;
  final ValueChanged<int>? onNavigateToTab;
  final VoidCallback? onLogout;
  final String? technicianName;
  final String? technicianRole;
  final String? avatarUrl;
  final String? initials;
  final TechnicianProfileData? profile;
  final int? workOrdersCount;
  final int? shoppingListCount;
  final int? syncPendingCount;
  final int? notificationsCount;
  final bool isStandalone;

  const TechnicianMenuScreen({
    super.key,
    this.onClose,
    this.onNavigateToTab,
    this.onLogout,
    this.technicianName,
    this.technicianRole,
    this.avatarUrl,
    this.initials,
    this.profile,
    this.workOrdersCount,
    this.shoppingListCount,
    this.syncPendingCount,
    this.notificationsCount,
    this.isStandalone = false,
  });

  String? _badgeText(int? count) =>
      (count != null && count > 0) ? '$count' : null;

  @override
  Widget build(BuildContext context) {
    final storage =
        GetIt.I.isRegistered<StorageService>() ? GetIt.I.get<StorageService>() : null;

    Widget buildMenuForLatest() {
      final resolvedProfile = storage?.technicianProfile?.data ?? profile;
      final loginPerson = storage?.userInfo?.data?.person;

      final fallbackLoginName = [
        loginPerson?.firstName?.trim() ?? '',
        loginPerson?.lastName?.trim() ?? '',
      ].where((s) => s.isNotEmpty).join(' ');

      final effectiveName = (technicianName?.trim().isNotEmpty ?? false)
          ? technicianName!.trim()
          : ((resolvedProfile?.displayName.isNotEmpty ?? false)
              ? resolvedProfile!.displayName
              : (fallbackLoginName.isNotEmpty
                  ? fallbackLoginName
                  : 'Technician'));

      final effectiveRole = (technicianRole?.trim().isNotEmpty ?? false)
          ? technicianRole!.trim()
          : (resolvedProfile?.formattedRoleWithBadge() ?? '');

      final effectiveAvatarUrl =
          resolvedProfile?.resolvedAvatarUrl ??
              TechnicianProfileData.resolveAvatarUrl(avatarUrl) ??
              TechnicianProfileData.resolveAvatarUrl(loginPerson?.avatarUrl);

      final effectiveInitials = (initials?.trim().isNotEmpty ?? false)
          ? initials!.trim()
          : ((resolvedProfile?.resolvedInitials.isNotEmpty ?? false)
              ? resolvedProfile!.resolvedInitials
              : TechnicianProfileData.initialsFromName(effectiveName));

      final menuBody = Container(
        width: 290.w,
        height: double.infinity,
        color: AppColors.white,
        child: SafeArea(
          top: false,
          bottom: true,
          child: Column(
            children: [
              /// Top Blue Header with User Info & Close Button
              TechnicianMenuHeader(
                name: effectiveName,
                roleWithId: effectiveRole,
                avatarUrl: effectiveAvatarUrl,
                initials: effectiveInitials,
                onClose: onClose,
              ),

            /// Scrollable List of Navigation Menu Items
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    TechnicianMenuItem(
                      icon: SvgPicture.asset(
                        AppAssets.icRoute,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                      title: "Today's Route",
                      onTap: () {
                        if (onNavigateToTab != null) {
                          onNavigateToTab!(0);
                        } else {
                          onClose?.call();
                        }
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: SvgPicture.asset(
                        AppAssets.icWrench,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                      title: 'Work Orders',
                      badgeText: _badgeText(workOrdersCount),
                      badgeColor: const Color(0xFFE2EDFE),
                      badgeTextColor: AppColors.primaryBlue,
                      onTap: () {
                        if (onNavigateToTab != null) {
                          onNavigateToTab!(3);
                        } else {
                          onClose?.call();
                          Navigator.of(context).pushNamed(Routes.workOrders);
                        }
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: SvgPicture.asset(
                        AppAssets.icShoppingList,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                      title: 'Shopping List',
                      badgeText: _badgeText(shoppingListCount),
                      badgeColor: const Color(0xFFFFF1D6),
                      badgeTextColor: const Color(0xFFC07000),
                      onTap: () {
                        onClose?.call();
                        Navigator.of(context).pushNamed(Routes.shoppingList);
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: Icon(
                        Icons.access_time_rounded,
                        size: 19.w,
                        color: AppColors.primaryBlue,
                      ),
                      title: 'Service History',
                      onTap: () {
                        onClose?.call();
                        Navigator.of(context).pushNamed(Routes.technicianServiceHistory);
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: SvgPicture.asset(
                        AppAssets.icProfile,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                      title: 'Customers',
                      onTap: () {
                        if (onNavigateToTab != null) {
                          onNavigateToTab!(2);
                        } else {
                          onClose?.call();
                        }
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: SvgPicture.asset(
                        AppAssets.icSync,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                      title: 'Sync Status',
                      badgeText: _badgeText(syncPendingCount),
                      badgeColor: const Color(0xFFFFE5E5),
                      badgeTextColor: const Color(0xFFD32F2F),
                      onTap: () {
                        onClose?.call();
                        Navigator.of(context).pushNamed(Routes.syncStatus);
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: SvgPicture.asset(
                        AppAssets.icBell,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                      title: 'Notifications',
                      badgeText: _badgeText(notificationsCount),
                      badgeColor: const Color(0xFFE2EDFE),
                      badgeTextColor: AppColors.primaryBlue,
                      onTap: () {
                        onClose?.call();
                        Navigator.of(context).pushNamed(Routes.technicianNotifications);
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: SvgPicture.asset(
                        AppAssets.icSettings,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                      title: 'Settings',
                      onTap: () {
                        onClose?.call();
                        Navigator.of(context).pushNamed(Routes.technicianSettings);
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: SvgPicture.asset(
                        AppAssets.icClock,
                        width: 19.w,
                        height: 19.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                      title: 'My day',
                      subtitle: 'Start and end your day,\nhours, breaks',
                      onTap: () {
                        onClose?.call();
                        Navigator.of(context).pushNamed(Routes.myDay);
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: Icon(
                        Icons.warning_amber_rounded,
                        size: 20.w,
                        color: AppColors.primaryBlue,
                      ),
                      title: 'Help & Support',
                      onTap: () {
                        onClose?.call();
                        Navigator.of(context).pushNamed(
                          Routes.technicianHelpSupport,
                        );
                      },
                    ),
                    _buildDivider(),

                    TechnicianMenuItem(
                      icon: SvgPicture.asset(
                        AppAssets.icLegalDocuments,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                      title: 'Legal & Terms',
                      onTap: () {
                        onClose?.call();
                        Navigator.of(context).pushNamed(
                          Routes.termsAndConditions,
                          arguments: const {
                            'documentIdOrType': 'terms_of_service',
                            'title': 'Terms & Conditions',
                          },
                        );
                      },
                    ),
                    16.verticalSpace,
                  ],
                ),
              ),
            ),

            /// Bottom Log out Pill Button
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              child: TechnicianLogoutButton(onLogout: onLogout),
            ),
          ],
        ),
      ),
    );

      if (!isStandalone) {
        return menuBody;
      }

      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Row(
          children: [
            menuBody,
            Expanded(
              child: GestureDetector(
                onTap: onClose ?? () => Navigator.of(context).maybePop(),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.35),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (storage == null) {
      return buildMenuForLatest();
    }
    return ValueListenableBuilder<int>(
      valueListenable: storage.technicianProfileVersion,
      builder: (_, __, ___) => buildMenuForLatest(),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF0F3F6),
    );
  }
}
