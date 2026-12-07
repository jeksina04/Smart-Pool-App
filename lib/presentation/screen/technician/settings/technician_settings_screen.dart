import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_profile_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_profile_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

import '../menu/widgets/technician_logout_button.dart';
import 'widgets/location_settings_card.dart';
import 'widgets/settings_tile_row.dart';
import 'widgets/technician_profile_card.dart';
import 'widgets/technician_settings_header_bar.dart';

/// Screen: "Settings" for Technician
class TechnicianSettingsScreen extends StatefulWidget {
  const TechnicianSettingsScreen({super.key});

  @override
  State<TechnicianSettingsScreen> createState() =>
      _TechnicianSettingsScreenState();
}

class _TechnicianSettingsScreenState extends State<TechnicianSettingsScreen> {
  TechnicianProfileData? _profile;
  bool _isLoading = false;
  bool _pushNotifications = true;
  bool _dataSaver = false;
  String _units = 'US';
  String _photoQuality = 'High';
  bool _shareLocation = true;
  int _syncPendingCount = 0;

  @override
  void initState() {
    super.initState();
    final storage =
        GetIt.I.isRegistered<StorageService>() ? GetIt.I.get<StorageService>() : null;
    _profile = storage?.technicianProfile?.data;
    _syncPendingCount = storage?.offlineSyncQueue.length ?? 0;
    _applyProfileSettings(_profile);
    _fetchProfile();
  }

  void _applyProfileSettings(TechnicianProfileData? data) {
    final s = data?.settings;
    if (s == null) return;
    if (s.pushNotifications != null) {
      _pushNotifications = s.pushNotifications!;
    }
    if (s.dataSaverWifiOnly != null) {
      _dataSaver = s.dataSaverWifiOnly!;
    }
    if (s.units != null && s.units!.trim().isNotEmpty) {
      _units = s.units!.trim();
    }
    if (s.photoQuality != null && s.photoQuality!.trim().isNotEmpty) {
      final q = s.photoQuality!.trim();
      _photoQuality = q[0].toUpperCase() + q.substring(1).toLowerCase();
    }
    if (s.shareLocationDuringJob != null) {
      _shareLocation = s.shareLocationDuringJob!;
    }
  }

  Future<void> _fetchProfile() async {
    if (_profile == null) {
      setState(() => _isLoading = true);
    }
    try {
      final res = GetIt.I.isRegistered<GetTechnicianProfile>()
          ? await GetIt.I.get<GetTechnicianProfile>().invoke()
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getProfile();
      if (!mounted) return;
      if (res.data != null) {
        if (GetIt.I.isRegistered<StorageService>()) {
          GetIt.I.get<StorageService>().technicianProfile = res;
        }
        setState(() {
          _profile = res.data;
          _applyProfileSettings(res.data);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  String get _profileSubtitle {
    final p = _profile;
    if (p == null) return 'Technician';
    final parts = <String>[
      if (p.role?.label?.trim().isNotEmpty ?? false) p.role!.label!.trim(),
      if (p.badgeId?.trim().isNotEmpty ?? false) p.badgeId!.trim(),
      if (p.rating?.average != null) '★ ${p.rating!.average!.toStringAsFixed(1)}',
    ];
    return parts.isNotEmpty ? parts.join(' · ') : 'Technician';
  }

  void _showSwitchCompanySheet() {
    final companies = _profile?.companies ?? const [];
    if (companies.length < 2) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Switch company',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                12.verticalSpace,
                ...companies.map((c) {
                  final name = c.name?.trim().isNotEmpty == true
                      ? c.name!.trim()
                      : 'Company';
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      name,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight:
                            c.isCurrent ? FontWeight.w700 : FontWeight.w500,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    subtitle: c.isCurrent
                        ? Text(
                            'Current company',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 12.sp,
                              color: AppColors.primaryBlue,
                            ),
                          )
                        : null,
                    trailing: c.isCurrent
                        ? const Icon(Icons.check_circle_rounded,
                            color: AppColors.primaryBlue)
                        : const Icon(Icons.chevron_right_rounded,
                            color: Color(0xFF9AA5B5)),
                    onTap: () {
                      Navigator.pop(ctx);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _profile == null) {
      return const FullScreenLoader();
    }

    final p = _profile;
    final displayName = (p?.displayName.isNotEmpty ?? false)
        ? p!.displayName
        : 'Technician';
    final displayInitials = (p?.resolvedInitials.isNotEmpty ?? false)
        ? p!.resolvedInitials
        : 'T';
    final roleLabel = (p?.role?.label?.trim().isNotEmpty ?? false)
        ? p!.role!.label!.trim()
        : 'Technician';
    final canSwitchCompany = p?.canSwitchCompany ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            /// Header bar with back button and centered title
            TechnicianSettingsHeaderBar(
              onBack: () => Navigator.of(context).maybePop(),
            ),

            /// Scrollable Body Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 1. Profile Summary Card
                    TechnicianProfileCard(
                      initials: displayInitials,
                      name: displayName,
                      subtitle: _profileSubtitle,
                      avatarUrl: p?.resolvedAvatarUrl,
                      onTap: () async {
                        await Navigator.of(context).pushNamed(
                          Routes.technicianMyProfile,
                          arguments: _profile,
                        );
                        if (mounted) {
                          setState(() {
                            _profile = GetIt.I.isRegistered<StorageService>()
                                ? GetIt.I.get<StorageService>()
                                    .technicianProfile
                                    ?.data
                                : _profile;
                          });
                        }
                      },
                    ),
                    16.verticalSpace,

                    /// 2. General Settings Card (Push notifications, Data saver, Units, Photo quality, etc.)
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x08102A50),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          /// Push notifications toggle
                          SettingsTileRow(
                            title: 'Push notifications',
                            trailing: Switch(
                              value: _pushNotifications,
                              onChanged: (val) {
                                setState(() => _pushNotifications = val);
                              },
                              activeColor: AppColors.white,
                              activeTrackColor: AppColors.primaryBlue,
                              inactiveThumbColor: AppColors.white,
                              inactiveTrackColor: const Color(0xFFD8DFE7),
                            ),
                          ),
                          _buildDivider(),

                          /// Data saver toggle
                          SettingsTileRow(
                            title: 'Data saver',
                            subtitle: 'Upload photos on Wi-Fi only',
                            trailing: Switch(
                              value: _dataSaver,
                              onChanged: (val) {
                                setState(() => _dataSaver = val);
                              },
                              activeColor: AppColors.white,
                              activeTrackColor: AppColors.primaryBlue,
                              inactiveThumbColor: AppColors.white,
                              inactiveTrackColor: const Color(0xFFD8DFE7),
                            ),
                          ),
                          _buildDivider(),

                          /// Units selector
                          SettingsTileRow(
                            title: 'Units',
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _units,
                                  style: TextStyle(
                                    fontFamily: AppTypography.poppinsFont,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                                4.horizontalSpace,
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20.w,
                                  color: const Color(0xFF9AA5B5),
                                ),
                              ],
                            ),
                            onTap: () {
                              setState(() {
                                _units = _units == 'US' ? 'Metric' : 'US';
                              });
                            },
                          ),
                          _buildDivider(),

                          /// Photo quality selector
                          SettingsTileRow(
                            title: 'Photo quality',
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _photoQuality,
                                  style: TextStyle(
                                    fontFamily: AppTypography.poppinsFont,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                                4.horizontalSpace,
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20.w,
                                  color: const Color(0xFF9AA5B5),
                                ),
                              ],
                            ),
                            onTap: () {
                              // Select photo quality
                            },
                          ),
                          _buildDivider(),

                          /// Sync status row with red badge (shown only when > 0)
                          SettingsTileRow(
                            leadingIcon: _buildIconContainer(
                              icon: Icons.sync_rounded,
                            ),
                            title: 'Sync status',
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_syncPendingCount > 0) ...[
                                  Container(
                                    width: 20.w,
                                    height: 20.w,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFFECEB),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '$_syncPendingCount',
                                      style: TextStyle(
                                        fontFamily: AppTypography.poppinsFont,
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFFD32F2F),
                                      ),
                                    ),
                                  ),
                                  8.horizontalSpace,
                                ],
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20.w,
                                  color: const Color(0xFF9AA5B5),
                                ),
                              ],
                            ),
                            onTap: () async {
                              await Navigator.of(context)
                                  .pushNamed(Routes.syncStatus);
                              if (mounted &&
                                  GetIt.I.isRegistered<StorageService>()) {
                                setState(() {
                                  _syncPendingCount = GetIt.I
                                      .get<StorageService>()
                                      .offlineSyncQueue
                                      .length;
                                });
                              }
                            },
                          ),
                          _buildDivider(),

                          /// Roles & permissions with pill badge
                          SettingsTileRow(
                            leadingIcon: _buildIconContainer(
                              icon: Icons.shield_outlined,
                            ),
                            title: 'Roles &\npermissions',
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 3.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF2F6),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Text(
                                    roleLabel,
                                    style: TextStyle(
                                      fontFamily: AppTypography.poppinsFont,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkNavy,
                                    ),
                                  ),
                                ),
                                8.horizontalSpace,
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20.w,
                                  color: const Color(0xFF9AA5B5),
                                ),
                              ],
                            ),
                            onTap: () {},
                          ),
                          if (canSwitchCompany) ...[
                            _buildDivider(),
                            SettingsTileRow(
                              leadingIcon: _buildIconContainer(
                                icon: Icons.business_rounded,
                              ),
                              title: 'Switch company',
                              subtitle: p?.companyName,
                              trailing: Icon(
                                Icons.chevron_right_rounded,
                                size: 20.w,
                                color: const Color(0xFF9AA5B5),
                              ),
                              onTap: _showSwitchCompanySheet,
                            ),
                          ],
                          _buildDivider(),

                          /// Change password
                          SettingsTileRow(
                            leadingIcon: _buildIconContainer(
                              icon: Icons.lock_outline_rounded,
                            ),
                            title: 'Change password',
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              size: 20.w,
                              color: const Color(0xFF9AA5B5),
                            ),
                            onTap: () {
                              Navigator.of(context)
                                  .pushNamed(Routes.changePassword);
                            },
                          ),
                          _buildDivider(),

                          /// Report a problem
                          SettingsTileRow(
                            leadingIcon: _buildIconContainer(
                              icon: Icons.warning_amber_rounded,
                            ),
                            title: 'Report a problem',
                            subtitle:
                                'Goes to your office with your sync log\nattached',
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              size: 20.w,
                              color: const Color(0xFF9AA5B5),
                            ),
                            onTap: () {},
                          ),
                        ],
                      ),
                    ),
                    24.verticalSpace,

                    /// 3. Location Section Header
                    Text(
                      'Location',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    12.verticalSpace,

                    /// 4. Location Settings Card
                    LocationSettingsCard(
                      isLocationSharingEnabled: _shareLocation,
                      onToggle: (val) {
                        setState(() => _shareLocation = val);
                      },
                      onPrivacyPolicyTap: () {},
                    ),
                    24.verticalSpace,

                    /// 5. App Version Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'App version',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textGrey,
                          ),
                        ),
                        Text(
                          '1.0.0 (build 24)',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                    20.verticalSpace,

                    /// 6. Log out button
                    const TechnicianLogoutButton(),
                    16.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconContainer({required IconData icon}) {
    return Container(
      width: 36.w,
      height: 36.w,
      decoration: BoxDecoration(
        color: const Color(0xFFE9F1FE),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 19.w,
          color: AppColors.primaryBlue,
        ),
      ),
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
