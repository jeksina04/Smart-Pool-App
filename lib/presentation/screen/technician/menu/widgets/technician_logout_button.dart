import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/logout_interactor.dart';
import 'package:flutter_skeleton/domain/repo/login_repo.dart';
import 'package:flutter_skeleton/presentation/screen/auth/login/data_source/login_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/presentation/service/technician_location_tracker.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// Shared technician logout button that calls POST /api/mob/logout with the
/// stored refresh token, clears stored tokens regardless of 200/401/failure,
/// stops location tracking, and returns to Sign In.
class TechnicianLogoutButton extends StatefulWidget {
  final VoidCallback? onLogout;

  const TechnicianLogoutButton({
    super.key,
    this.onLogout,
  });

  @override
  State<TechnicianLogoutButton> createState() => _TechnicianLogoutButtonState();
}

class _TechnicianLogoutButtonState extends State<TechnicianLogoutButton> {
  bool _isLoggingOut = false;
  String? _pendingLogoutIdempotencyKey;

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);

    _pendingLogoutIdempotencyKey ??= ApiService.generateUuidV4();
    final storage = GetIt.I.get<StorageService>();
    final storedRefresh = storage.refreshToken.trim().isNotEmpty
        ? storage.refreshToken.trim()
        : (storage.userInfo?.data?.refreshToken?.trim() ?? '');

    try {
      await (GetIt.I.isRegistered<Logout>()
          ? GetIt.I.get<Logout>()(
              refreshToken: storedRefresh,
              idempotencyKey: _pendingLogoutIdempotencyKey,
            )
          : LoginRepo(LoginDataSourceImpl()).logout(
              refreshToken: storedRefresh,
              idempotencyKey: _pendingLogoutIdempotencyKey,
            ));
    } catch (e) {
      // 401 means the session had already ended; network/other failures also
      // proceed with local token cleanup and redirect to Sign In.
      debugPrint('Logout API call completed with error (clearing local tokens): $e');
    } finally {
      _pendingLogoutIdempotencyKey = null;
      try {
        GetIt.I.get<TechnicianLocationTracker>().stop();
      } catch (_) {}
      await storage.clear();
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
      if (widget.onLogout != null) {
        widget.onLogout!();
      } else if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          Routes.login,
          (route) => false,
        );
      } else if (GetIt.I.isRegistered<NavigationService>()) {
        GetIt.I.get<NavigationService>().pushNamedAndRemoveUntil(
              Routes.login,
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 48.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: const Color(0xFFE5E9F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoggingOut ? null : _handleLogout,
          borderRadius: BorderRadius.circular(24.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _isLoggingOut
                ? [
                    SizedBox(
                      width: 18.w,
                      height: 18.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    8.horizontalSpace,
                    Text(
                      'Logging out...',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ]
                : [
                    Icon(
                      Icons.logout_rounded,
                      size: 18.w,
                      color: AppColors.darkNavy,
                    ),
                    8.horizontalSpace,
                    Text(
                      'Log out',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}
