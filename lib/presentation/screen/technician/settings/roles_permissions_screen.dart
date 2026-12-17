import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_roles_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_roles_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

class RolesPermissionsScreen extends StatefulWidget {
  final String? initialName;
  final String? initialRoleLabel;

  const RolesPermissionsScreen({
    super.key,
    this.initialName,
    this.initialRoleLabel,
  });

  @override
  State<RolesPermissionsScreen> createState() => _RolesPermissionsScreenState();
}

class _RolesPermissionsScreenState extends State<RolesPermissionsScreen> {
  static const Color _bgColor = Color(0xFFF7FAFC);
  static const Color _mutedGrey = Color(0xFF6B7280);
  static const Color _cardBorder = Color(0xFFE8EDF3);
  static const Color _dividerColor = Color(0xFFF0F3F7);
  static const Color _disabledColor = Color(0xFF9CA3AF);
  static const Color _checkGreen = Color(0xFF10B981);

  TechnicianRolesData? _data;
  bool _isLoading = true;
  String? _errorMessage;
  int _selectedRoleIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  Future<TechnicianRolesResModel> _fetchRoles() {
    if (GetIt.I.isRegistered<GetTechnicianRoles>()) {
      return GetIt.I.get<GetTechnicianRoles>().call();
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl()).getRoles();
  }

  Future<void> _loadRoles({bool preserveSelection = false}) async {
    final previousKey = preserveSelection &&
            _data != null &&
            _selectedRoleIndex >= 0 &&
            _selectedRoleIndex < _data!.roles.length
        ? _data!.roles[_selectedRoleIndex].key
        : null;

    if (!preserveSelection) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final res = await _fetchRoles();
      if (!mounted) return;

      final data = res.data;
      if (data == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = res.message?.trim().isNotEmpty == true
              ? res.message!.trim()
              : 'Unable to load roles and permissions.';
        });
        return;
      }

      var nextIndex = data.initialRoleIndex();
      if (previousKey != null) {
        final matched = data.roles.indexWhere((r) => r.key == previousKey);
        if (matched >= 0) nextIndex = matched;
      }

      setState(() {
        _data = data;
        _selectedRoleIndex = nextIndex;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message.trim().isNotEmpty
            ? e.message
            : 'Unable to load roles and permissions.';
      });
    } catch (e, stack) {
      debugPrint('Failed to load roles & permissions: $e\n$stack');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Something went wrong while loading roles.';
      });
    }
  }

  String _resolveTechnicianName() {
    if (GetIt.I.isRegistered<StorageService>()) {
      final storedName =
          GetIt.I.get<StorageService>().technicianProfile?.data?.displayName;
      if (storedName != null && storedName.trim().isNotEmpty) {
        return storedName.trim();
      }
    }
    final fallback = widget.initialName?.trim();
    if (fallback != null && fallback.isNotEmpty) {
      return fallback;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _data == null) {
      return const FullScreenLoader();
    }

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _errorMessage != null && _data == null
                  ? _buildErrorState()
                  : _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.chevron_left_rounded,
                size: 24.w,
                color: AppColors.darkNavy,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Roles & permissions',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
          ),
          SizedBox(width: 38.w),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shield_outlined,
              size: 40.w,
              color: _disabledColor,
            ),
            12.verticalSpace,
            Text(
              _errorMessage ?? 'Unable to load roles and permissions.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.5.sp,
                color: _mutedGrey,
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () => _loadRoles(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 22.w,
                  vertical: 10.h,
                ),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final data = _data!;
    final roles = data.roles;
    final hasValidIndex =
        roles.isNotEmpty && _selectedRoleIndex < roles.length;
    final selectedRole = hasValidIndex ? roles[_selectedRoleIndex] : null;
    final capabilities = selectedRole?.capabilities ?? const <RoleCapabilityItem>[];

    final technicianName = _resolveTechnicianName();
    final signedInRoleLabel = (data.myRole?.label?.trim().isNotEmpty == true)
        ? data.myRole!.label!.trim()
        : (widget.initialRoleLabel?.trim().isNotEmpty == true)
            ? widget.initialRoleLabel!.trim()
            : (selectedRole?.label?.trim() ?? '');

    return RefreshIndicator(
      color: AppColors.primaryBlue,
      onRefresh: () => _loadRoles(preserveSelection: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Switch role to see what the app allows. The app hides what a role cannot do — the backend still has to enforce it.',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w400,
                color: _mutedGrey,
                height: 1.45,
              ),
            ),
            if (roles.isNotEmpty) ...[
              14.verticalSpace,
              _buildRoleSwitcher(roles),
            ],
            14.verticalSpace,
            _buildSignedInCard(
              name: technicianName,
              signedInRoleLabel: signedInRoleLabel,
            ),
            18.verticalSpace,
            Text(
              'What this role can do',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
            10.verticalSpace,
            _buildCapabilitiesCard(capabilities),
            if (data.note != null && data.note!.isNotEmpty) ...[
              14.verticalSpace,
              _buildNoteBanner(data.note!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRoleSwitcher(List<TechnicianRoleItem> roles) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(roles.length, (index) {
          final role = roles[index];
          final isSelected = index == _selectedRoleIndex;
          final label = (role.label ?? role.key ?? '').trim();

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (_selectedRoleIndex == index) return;
                setState(() => _selectedRoleIndex = index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(22.r),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? AppColors.white : AppColors.darkNavy,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSignedInCard({
    required String name,
    required String signedInRoleLabel,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF4FB),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.person_outline_rounded,
              size: 22.w,
              color: AppColors.primaryBlue,
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (name.isNotEmpty) ...[
                  Text(
                    name,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  2.verticalSpace,
                ],
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: _mutedGrey,
                    ),
                    children: [
                      const TextSpan(text: 'Signed in as '),
                      TextSpan(
                        text: signedInRoleLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapabilitiesCard(List<RoleCapabilityItem> capabilities) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: capabilities.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Text(
                'No capabilities listed for this role.',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.sp,
                  color: _mutedGrey,
                ),
              ),
            )
          : Column(
              children: List.generate(capabilities.length, (index) {
                final cap = capabilities[index];
                final isLast = index == capabilities.length - 1;
                return Column(
                  children: [
                    _buildCapabilityRow(cap),
                    if (!isLast)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: _dividerColor,
                      ),
                  ],
                );
              }),
            ),
    );
  }

  Widget _buildCapabilityRow(RoleCapabilityItem capability) {
    final label = (capability.label ?? capability.key ?? '').trim();
    final allowed = capability.allowed;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              color: allowed ? _checkGreen : Colors.transparent,
              borderRadius: BorderRadius.circular(6.r),
              border: allowed
                  ? null
                  : Border.all(
                      color: _disabledColor,
                      width: 1.5,
                    ),
            ),
            child: allowed
                ? Icon(
                    Icons.check_rounded,
                    size: 15.w,
                    color: AppColors.white,
                  )
                : null,
          ),
          12.horizontalSpace,
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                height: 1.35,
                color: allowed ? AppColors.darkNavy : _disabledColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteBanner(String note) {
    const highlightPhrase = 'six roles in total';
    final matchIndex = note.toLowerCase().indexOf(highlightPhrase);

    final baseStyle = TextStyle(
      fontFamily: AppTypography.poppinsFont,
      fontSize: 12.sp,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: const Color(0xFF475569),
    );

    final textSpan = matchIndex >= 0
        ? TextSpan(
            style: baseStyle,
            children: [
              TextSpan(text: note.substring(0, matchIndex)),
              TextSpan(
                text: note.substring(
                  matchIndex,
                  matchIndex + highlightPhrase.length,
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
              TextSpan(text: note.substring(matchIndex + highlightPhrase.length)),
            ],
          )
        : TextSpan(text: note, style: baseStyle);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FA),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text.rich(textSpan),
    );
  }
}
