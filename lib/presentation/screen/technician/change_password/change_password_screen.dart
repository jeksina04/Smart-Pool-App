import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/domain/interactor/otp_interactor.dart';
import 'package:flutter_skeleton/domain/model/reset_password_model.dart';
import 'package:flutter_skeleton/domain/repo/otp_repo.dart';
import 'package:flutter_skeleton/presentation/screen/auth/verify/data_source/otp_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/screen/technician/menu/widgets/technician_logout_button.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

import 'widgets/change_password_header_bar.dart';

/// Screen: "Change password" for technician
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;

  String? _currentPasswordError;
  String? _newPasswordError;
  String? _confirmPasswordError;

  String? _pendingIdempotencyKey;
  String? _lastSubmittedSignature;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showSuccessToast(String message) {
    if (GetIt.I.isRegistered<ToastService>()) {
      GetIt.I.get<ToastService>().successToast(context, message);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xff87cc6c),
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ),
    );
  }

  void _showErrorToast(String message) {
    if (GetIt.I.isRegistered<ToastService>()) {
      GetIt.I.get<ToastService>().errorToast(context, message);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xffdd5a5a),
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ),
    );
  }

  Future<void> _onUpdatePasswordPressed() async {
    if (_isSubmitting) return;

    final currentPassword = _currentPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    String? currentErr;
    String? newErr;
    String? confirmErr;

    if (currentPassword.isEmpty) {
      currentErr = 'Please enter your current password.';
    }
    if (newPassword.length < 8) {
      newErr = 'New password must be at least 8 characters.';
    }
    if (confirmPassword.isEmpty) {
      confirmErr = 'Please confirm your new password.';
    } else if (newPassword != confirmPassword) {
      confirmErr = 'Passwords do not match.';
    }

    if (currentErr != null || newErr != null || confirmErr != null) {
      setState(() {
        _currentPasswordError = currentErr;
        _newPasswordError = newErr;
        _confirmPasswordError = confirmErr;
      });
      return;
    }

    FocusScope.of(context).unfocus();

    final signature = '$currentPassword\u0000$newPassword\u0000$confirmPassword';
    if (_lastSubmittedSignature != signature ||
        _pendingIdempotencyKey == null) {
      _lastSubmittedSignature = signature;
      _pendingIdempotencyKey = ApiService.generateUuidV4();
    }
    final keyUuid = _pendingIdempotencyKey!;

    setState(() {
      _isSubmitting = true;
      _currentPasswordError = null;
      _newPasswordError = null;
      _confirmPasswordError = null;
    });

    try {
      final request = ResetPasswordReqModel(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      final res = GetIt.I.isRegistered<ResetPassword>()
          ? await GetIt.I.get<ResetPassword>().invoke(
                request,
                idempotencyKey: keyUuid,
              )
          : await OtpRepo(OtpDataSourceImpl()).resetPassword(
              request,
              idempotencyKey: keyUuid,
            );

      if (!mounted) return;

      if (res.success == false) {
        final msg = (res.message?.trim().isNotEmpty == true)
            ? res.message!.trim()
            : 'Unable to update password.';
        setState(() => _isSubmitting = false);
        _showErrorToast(msg);
        return;
      }

      _pendingIdempotencyKey = null;
      _lastSubmittedSignature = null;

      final successMessage = (res.data?.message?.trim().isNotEmpty == true)
          ? res.data!.message!.trim()
          : (res.message?.trim().isNotEmpty == true)
              ? res.message!.trim()
              : 'Your password has been changed successfully.';

      _showSuccessToast(successMessage);
      await TechnicianLogoutButton.performLogout(
        context,
        beforeNavigate: () {
          if (mounted) {
            setState(() => _isSubmitting = false);
          }
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _handleApiError(e);
    } catch (e, stack) {
      debugPrint('Change password failed: $e\n$stack');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showErrorToast('Something went wrong. Please try again.');
    }
  }

  void _handleApiError(ApiException e) {
    final msg = e.message.trim().isNotEmpty
        ? e.message.trim()
        : 'Unable to update password.';
    final code = e.code?.trim().toUpperCase();
    final field = e.details?['field']?.toString().trim();

    String? currentErr;
    String? newErr;
    String? confirmErr;

    if (code == 'INVALID_CURRENT_PASSWORD' || field == 'currentPassword') {
      currentErr = msg;
    } else if (code == 'VALIDATION_ERROR' || e.statusCode == 422) {
      if (field == 'newPassword') {
        newErr = msg;
      } else if (field == 'confirmPassword') {
        confirmErr = msg;
      } else if (msg.toLowerCase().contains('match')) {
        confirmErr = msg;
      } else if (msg.toLowerCase().contains('current')) {
        currentErr = msg;
      } else if (msg.toLowerCase().contains('8') ||
          msg.toLowerCase().contains('character') ||
          msg.toLowerCase().contains('password')) {
        newErr = msg;
      }
    }

    setState(() {
      _isSubmitting = false;
      if (currentErr != null) _currentPasswordError = currentErr;
      if (newErr != null) _newPasswordError = newErr;
      if (confirmErr != null) _confirmPasswordError = confirmErr;
    });
    _showErrorToast(msg);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            /// Header bar with back button and centered title
            ChangePasswordHeaderBar(
              title: 'Change password',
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
                    /// Current password field
                    _buildFieldLabel('Current password'),
                    8.verticalSpace,
                    _buildPasswordField(
                      controller: _currentPasswordController,
                      hintText: '••••••••',
                      obscureText: _obscureCurrent,
                      errorText: _currentPasswordError,
                      onChanged: (_) {
                        if (_currentPasswordError != null) {
                          setState(() => _currentPasswordError = null);
                        }
                      },
                      onToggleVisibility: () {
                        setState(() => _obscureCurrent = !_obscureCurrent);
                      },
                    ),
                    20.verticalSpace,

                    /// New password field
                    _buildFieldLabel('New password'),
                    8.verticalSpace,
                    _buildPasswordField(
                      controller: _newPasswordController,
                      hintText: 'At least 8 characters',
                      obscureText: _obscureNew,
                      errorText: _newPasswordError,
                      onChanged: (_) {
                        if (_newPasswordError != null) {
                          setState(() => _newPasswordError = null);
                        }
                      },
                      onToggleVisibility: () {
                        setState(() => _obscureNew = !_obscureNew);
                      },
                    ),
                    20.verticalSpace,

                    /// Confirm new password field
                    _buildFieldLabel('Confirm new password'),
                    8.verticalSpace,
                    _buildPasswordField(
                      controller: _confirmPasswordController,
                      hintText: 'Repeat it',
                      obscureText: _obscureConfirm,
                      errorText: _confirmPasswordError,
                      onChanged: (_) {
                        if (_confirmPasswordError != null) {
                          setState(() => _confirmPasswordError = null);
                        }
                      },
                      onToggleVisibility: () {
                        setState(() => _obscureConfirm = !_obscureConfirm);
                      },
                    ),
                    16.verticalSpace,

                    /// Info / Helper note card
                    _buildInfoCard(),
                    28.verticalSpace,

                    /// Update password Primary Button
                    _buildUpdatePasswordButton(),
                    24.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 14.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.darkNavy,
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required bool obscureText,
    bool showToggleIcon = true,
    String? errorText,
    ValueChanged<String>? onChanged,
    VoidCallback? onToggleVisibility,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 52.h,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(26.r),
            border: hasError
                ? Border.all(color: const Color(0xFFDD5A5A), width: 1.2)
                : null,
            boxShadow: const [
              BoxShadow(
                color: Color(0x06102A50),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              /// Leading lock outline icon
              Icon(
                Icons.lock_outline_rounded,
                size: 20.w,
                color: const Color(0xFF7B8794),
              ),
              12.horizontalSpace,

              /// Text Field
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscureText,
                  enabled: !_isSubmitting,
                  onChanged: onChanged,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkNavy,
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF9AA5B5),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),

              /// Trailing eye visibility icon (if enabled)
              if (showToggleIcon)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggleVisibility,
                  child: Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: Icon(
                      obscureText
                          ? Icons.remove_red_eye_outlined
                          : Icons.visibility_off_outlined,
                      size: 20.w,
                      color: const Color(0xFF7B8794),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (hasError) ...[
          6.verticalSpace,
          Padding(
            padding: EdgeInsets.only(left: 14.w),
            child: Text(
              errorText,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFDD5A5A),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        'Use at least 8 characters. A longer passphrase beats a short complicated one.',
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 12.sp,
          fontWeight: FontWeight.w400,
          color: AppColors.textGrey,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildUpdatePasswordButton() {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _onUpdatePasswordPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          disabledBackgroundColor: AppColors.primaryBlue.withValues(alpha: 0.7),
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: _isSubmitting
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.white,
                ),
              )
            : Text(
                'Update password',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
      ),
    );
  }
}
