import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_badges_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_profile_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_profile_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';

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
  String? _errorMessage;
  bool _pushNotifications = true;
  bool _dataSaver = false;
  String _units = 'US';
  String _photoQuality = 'High';
  bool _shareLocation = true;
  int _syncPendingCount = 0;
  String _appVersion = '';
  final Set<String> _savingSettingKeys = <String>{};
  final Map<String, int> _settingReqSeq = <String, int>{};

  Future<TechnicianProfileResModel> _callPatchProfile({
    required Map<String, dynamic> fields,
    required String idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<PatchTechnicianProfile>()) {
      return GetIt.I.get<PatchTechnicianProfile>()(
        fields: fields,
        idempotencyKey: idempotencyKey,
      );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl()).patchProfile(
      fields: fields,
      idempotencyKey: idempotencyKey,
    );
  }

  String _extractSettingError(Object e) {
    if (e is ApiException) return e.message;
    if (e is HttpException) return e.message;
    if (e is SocketException) return 'Internet not connected';
    return 'Unable to update setting.';
  }

  void _showSettingErrorSnackBar(
    String message, {
    required VoidCallback onRetry,
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: onRetry,
          ),
        ),
      );
  }

  Future<void> _updateSetting({
    required String key,
    required dynamic payloadValue,
    required VoidCallback applyOptimistic,
    required VoidCallback revertValue,
    String? idempotencyKey,
  }) async {
    if (_savingSettingKeys.contains(key)) return;
    final keyUuid = idempotencyKey ?? ApiService.generateUuidV4();
    final seq = (_settingReqSeq[key] ?? 0) + 1;
    _settingReqSeq[key] = seq;

    setState(() {
      _savingSettingKeys.add(key);
      applyOptimistic();
    });

    try {
      final res = await _callPatchProfile(
        fields: <String, dynamic>{key: payloadValue},
        idempotencyKey: keyUuid,
      );
      if (!mounted || _settingReqSeq[key] != seq) return;

      if (res.success == false || res.data == null) {
        final msg = (res.message?.trim().isNotEmpty ?? false)
            ? res.message!.trim()
            : 'Unable to update setting.';
        setState(() {
          _savingSettingKeys.remove(key);
          revertValue();
        });
        _showSettingErrorSnackBar(
          msg,
          onRetry: () => _updateSetting(
            key: key,
            payloadValue: payloadValue,
            applyOptimistic: applyOptimistic,
            revertValue: revertValue,
            idempotencyKey: keyUuid,
          ),
        );
        return;
      }

      if (GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().technicianProfile = res;
      }
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
      setState(() {
        _savingSettingKeys.remove(key);
        _profile = res.data;
        _applyProfileSettings(res.data);
      });
    } catch (e) {
      if (!mounted || _settingReqSeq[key] != seq) return;
      final msg = _extractSettingError(e);
      setState(() {
        _savingSettingKeys.remove(key);
        revertValue();
      });
      _showSettingErrorSnackBar(
        msg,
        onRetry: () => _updateSetting(
          key: key,
          payloadValue: payloadValue,
          applyOptimistic: applyOptimistic,
          revertValue: revertValue,
          idempotencyKey: keyUuid,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    final storage = GetIt.I.isRegistered<StorageService>()
        ? GetIt.I.get<StorageService>()
        : null;
    _profile = storage?.technicianProfile?.data;
    _syncPendingCount = storage?.offlineSyncQueue.length ?? 0;
    _applyProfileSettings(_profile);
    _loadAppVersion();
    _fetchProfile();
    _fetchBadges();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      final version = info.version.trim();
      final build = info.buildNumber.trim();
      setState(() {
        if (version.isNotEmpty && build.isNotEmpty) {
          _appVersion = '$version (build $build)';
        } else {
          _appVersion = version;
        }
      });
    } catch (_) {}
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

  Future<void> _onRefresh() async {
    await Future.wait([
      _fetchProfile(showFullLoader: false),
      _fetchBadges(),
    ]);
  }

  Future<void> _fetchBadges() async {
    try {
      final res = GetIt.I.isRegistered<GetTechnicianBadges>()
          ? await GetIt.I.get<GetTechnicianBadges>().invoke()
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getBadges();
      if (!mounted) return;
      final pending = res.data?.syncPending;
      if (pending != null) {
        setState(() {
          _syncPendingCount = pending;
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchProfile({bool showFullLoader = true}) async {
    if (_profile == null && showFullLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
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
          _errorMessage = null;
        });
      } else {
        setState(() {
          _isLoading = false;
          if (_profile == null) {
            _errorMessage = res.message?.trim().isNotEmpty == true
                ? res.message!.trim()
                : 'Unable to load profile.';
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      String msg = 'Unable to load profile.';
      if (e is ApiException) {
        msg = e.message;
      } else if (e is HttpException) {
        msg = e.message;
      } else if (e is SocketException) {
        msg = 'Internet not connected';
      }
      setState(() {
        _isLoading = false;
        if (_profile == null) {
          _errorMessage = msg;
        }
      });
    }
  }

  String get _profileSubtitle {
    final p = _profile;
    if (p == null) return 'Technician';
    final badgeText = p.formattedBadgeId;
    final parts = <String>[
      if (p.role?.label?.trim().isNotEmpty ?? false) p.role!.label!.trim(),
      if (badgeText != null) badgeText,
      if (p.rating?.average != null)
        '★ ${p.rating!.average!.toStringAsFixed(1)}',
    ];
    return parts.isNotEmpty ? parts.join(' · ') : 'Technician';
  }

  void _showOptionSheet({
    required String title,
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                12.verticalSpace,
                ...options.map((opt) {
                  final isSelected =
                      opt.toLowerCase() == selectedValue.toLowerCase();
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      opt,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primaryBlue
                            : AppColors.darkNavy,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_rounded,
                            color: AppColors.primaryBlue)
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      onSelected(opt);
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
                  final role = c.roleLabel?.trim() ?? '';
                  final subtitleParts = <String>[
                    if (role.isNotEmpty) role,
                    if (c.isCurrent) 'Current',
                  ];
                  final subtitleText = subtitleParts.join(' · ');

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
                    subtitle: subtitleText.isNotEmpty
                        ? Text(
                            subtitleText,
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 12.sp,
                              color: c.isCurrent
                                  ? AppColors.primaryBlue
                                  : AppColors.textGrey,
                            ),
                          )
                        : null,
                    trailing: c.isCurrent
                        ? const Icon(Icons.check_rounded,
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

    String? currentCompanyName = p?.companyName;
    if (canSwitchCompany) {
      for (final c in p!.companies) {
        if (c.isCurrent && (c.name?.trim().isNotEmpty ?? false)) {
          currentCompanyName = c.name!.trim();
          break;
        }
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            /// Header bar with back button and centered title
            TechnicianSettingsHeaderBar(
              onBack: () => Navigator.of(context).maybePop(),
            ),

            /// Body content
            Expanded(
              child: (_isLoading && _profile == null)
                  ? const FullScreenLoader()
                  : (_profile == null && _errorMessage != null)
                      ? _buildErrorState(_errorMessage!)
                      : RefreshIndicator(
                          onRefresh: _onRefresh,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 8.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// 1. Profile Summary Card
                                Builder(
                                  builder: (context) {
                                    Widget buildSummaryCard(
                                      TechnicianProfileData? currentProfile,
                                    ) {
                                      final latestName =
                                          (currentProfile?.displayName
                                                      .isNotEmpty ??
                                                  false)
                                              ? currentProfile!.displayName
                                              : displayName;
                                      final latestInitials =
                                          (currentProfile?.resolvedInitials
                                                      .isNotEmpty ??
                                                  false)
                                              ? currentProfile!.resolvedInitials
                                              : displayInitials;
                                      return TechnicianProfileCard(
                                        initials: latestInitials,
                                        name: latestName,
                                        subtitle: _profileSubtitle,
                                        avatarUrl:
                                            currentProfile?.resolvedAvatarUrl,
                                        onTap: () async {
                                          await Navigator.of(context).pushNamed(
                                            Routes.technicianMyProfile,
                                            arguments:
                                                currentProfile ?? _profile,
                                          );
                                          if (mounted) {
                                            setState(() {
                                              _profile = GetIt.I.isRegistered<
                                                      StorageService>()
                                                  ? GetIt.I
                                                      .get<StorageService>()
                                                      .technicianProfile
                                                      ?.data
                                                  : _profile;
                                            });
                                          }
                                        },
                                      );
                                    }

                                    if (!GetIt.I
                                        .isRegistered<StorageService>()) {
                                      return buildSummaryCard(p);
                                    }
                                    final storage =
                                        GetIt.I.get<StorageService>();
                                    return ValueListenableBuilder<int>(
                                      valueListenable:
                                          storage.technicianProfileVersion,
                                      builder: (_, __, ___) => buildSummaryCard(
                                        storage.technicianProfile?.data ?? p,
                                      ),
                                    );
                                  },
                                ),
                                16.verticalSpace,

                                /// 2. General Settings Card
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
                                            final prev = _pushNotifications;
                                            _updateSetting(
                                              key: 'pushNotifications',
                                              payloadValue: val,
                                              applyOptimistic: () =>
                                                  _pushNotifications = val,
                                              revertValue: () =>
                                                  _pushNotifications = prev,
                                            );
                                          },
                                          activeThumbColor: AppColors.white,
                                          activeTrackColor:
                                              AppColors.primaryBlue,
                                          inactiveThumbColor: AppColors.white,
                                          inactiveTrackColor:
                                              const Color(0xFFD8DFE7),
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
                                            final prev = _dataSaver;
                                            _updateSetting(
                                              key: 'dataSaverWifiOnly',
                                              payloadValue: val,
                                              applyOptimistic: () =>
                                                  _dataSaver = val,
                                              revertValue: () =>
                                                  _dataSaver = prev,
                                            );
                                          },
                                          activeThumbColor: AppColors.white,
                                          activeTrackColor:
                                              AppColors.primaryBlue,
                                          inactiveThumbColor: AppColors.white,
                                          inactiveTrackColor:
                                              const Color(0xFFD8DFE7),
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
                                                fontFamily:
                                                    AppTypography.poppinsFont,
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
                                        onTap: () => _showOptionSheet(
                                          title: 'Units',
                                          options: const ['US', 'Metric'],
                                          selectedValue: _units,
                                          onSelected: (val) {
                                            if (val == _units) return;
                                            final prev = _units;
                                            _updateSetting(
                                              key: 'units',
                                              payloadValue: val,
                                              applyOptimistic: () =>
                                                  _units = val,
                                              revertValue: () => _units = prev,
                                            );
                                          },
                                        ),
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
                                                fontFamily:
                                                    AppTypography.poppinsFont,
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
                                        onTap: () => _showOptionSheet(
                                          title: 'Photo quality',
                                          options: const [
                                            'High',
                                            'Medium',
                                            'Low',
                                          ],
                                          selectedValue: _photoQuality,
                                          onSelected: (val) {
                                            if (val.toLowerCase() ==
                                                _photoQuality.toLowerCase()) {
                                              return;
                                            }
                                            final prev = _photoQuality;
                                            _updateSetting(
                                              key: 'photoQuality',
                                              payloadValue: val.toLowerCase(),
                                              applyOptimistic: () =>
                                                  _photoQuality = val,
                                              revertValue: () =>
                                                  _photoQuality = prev,
                                            );
                                          },
                                        ),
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
                                                    fontFamily: AppTypography
                                                        .poppinsFont,
                                                    fontSize: 10.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        const Color(0xFFD32F2F),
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
                                              GetIt.I.isRegistered<
                                                  StorageService>()) {
                                            setState(() {
                                              _syncPendingCount = GetIt.I
                                                  .get<StorageService>()
                                                  .offlineSyncQueue
                                                  .length;
                                            });
                                          }
                                          _fetchBadges();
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
                                                borderRadius:
                                                    BorderRadius.circular(10.r),
                                              ),
                                              child: Text(
                                                roleLabel,
                                                style: TextStyle(
                                                  fontFamily:
                                                      AppTypography.poppinsFont,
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
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            Routes.technicianRolesPermissions,
                                            arguments: {
                                              'name': displayName,
                                              'roleLabel': roleLabel,
                                            },
                                          );
                                        },
                                      ),
                                      if (canSwitchCompany) ...[
                                        _buildDivider(),
                                        SettingsTileRow(
                                          leadingIcon: _buildIconContainer(
                                            icon: Icons.business_rounded,
                                          ),
                                          title: 'Switch company',
                                          subtitle: currentCompanyName,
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
                                          Navigator.of(context).pushNamed(
                                            Routes.technicianChangePassword,
                                          );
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
                                        onTap: () {
                                          Navigator.of(context).pushNamed(
                                            Routes.technicianHelpSupport,
                                          );
                                        },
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
                                    final prev = _shareLocation;
                                    _updateSetting(
                                      key: 'shareLocationDuringJob',
                                      payloadValue: val,
                                      applyOptimistic: () =>
                                          _shareLocation = val,
                                      revertValue: () => _shareLocation = prev,
                                    );
                                  },
                                  onPrivacyPolicyTap: () {
                                    Navigator.of(context).pushNamed(
                                      Routes.termsAndConditions,
                                      arguments: const {
                                        'documentIdOrType': 'privacy_policy',
                                        'title': 'Privacy Policy',
                                      },
                                    );
                                  },
                                ),
                                24.verticalSpace,

                                /// 5. App Version Row
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                                      _appVersion.isNotEmpty
                                          ? _appVersion
                                          : '—',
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () {
                _fetchProfile(showFullLoader: true);
                _fetchBadges();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: const Text('Retry'),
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
