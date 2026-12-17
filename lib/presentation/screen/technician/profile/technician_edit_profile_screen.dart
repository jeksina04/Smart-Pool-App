import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/countries_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/otp_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_profile_interactor.dart';
import 'package:flutter_skeleton/domain/model/countries_model.dart';
import 'package:flutter_skeleton/domain/model/otp_model.dart';
import 'package:flutter_skeleton/domain/repo/otp_repo.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/auth/verify/data_source/otp_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/screen/auth/verify/widgets/otp_input_widget.dart';
import 'package:flutter_skeleton/presentation/screen/technician/add_customer/widgets/country_picker_bottom_sheet.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

import 'widgets/tech_profile_header_bar.dart';

/// Screen: "Edit profile" for technician
/// Supports PATCH /api/mob/technician/profile (Edit name) and
/// POST /api/mob/otp/send + POST /api/mob/otp/verify (change_phone) with Forgot Password OTP UI.
class TechnicianEditProfileScreen extends StatefulWidget {
  final String initialName;
  final String initialMobile;
  final String initialEmail;

  const TechnicianEditProfileScreen({
    super.key,
    this.initialName = 'Ray Delgado',
    this.initialMobile = '(555) 014-8823',
    this.initialEmail = 'ray@nsppoolspa.com',
  });

  @override
  State<TechnicianEditProfileScreen> createState() =>
      _TechnicianEditProfileScreenState();
}

class _TechnicianEditProfileScreenState
    extends State<TechnicianEditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _emailController;
  final FocusNode _mobileFocusNode = FocusNode();

  List<CountryItem> _countries = const [];
  CountryItem _selectedCountry = CountryItem.fallbackUs();
  bool _userSelectedCountry = false;

  late String _initialPhoneE164;
  String? _nameError;
  String? _mobileError;
  String? _otpError;

  bool _isSavingName = false;
  bool _isSendingOtp = false;
  bool _isVerifyingOtp = false;

  String? _saveNameIdempotencyKey;
  String? _sendOtpIdempotencyKey;
  String? _verifyOtpIdempotencyKey;

  bool _isOtpSent = false;
  int _secondsLeft = 30;
  Timer? _timer;
  String _enteredOtp = '';
  int _otpResetKey = 0;
  SendOtpData? _sendOtpData;
  String? _otpSentPhoneE164;

  bool _isPhoneVerified = false;
  String? _verifiedPhoneE164;
  String? _phoneVerificationToken;
  String? _verifiedMessage;

  @override
  void initState() {
    super.initState();
    final cachedProfile = GetIt.I.isRegistered<StorageService>()
        ? GetIt.I.get<StorageService>().technicianProfile?.data
        : null;

    final resolvedName = (widget.initialName.trim().isNotEmpty)
        ? widget.initialName.trim()
        : (cachedProfile?.displayName ?? '');
    final rawMobile = widget.initialMobile.trim().isNotEmpty
        ? widget.initialMobile.trim()
        : (cachedProfile?.contact?.phone?.trim() ?? '');
    final rawEmail = widget.initialEmail.trim().isNotEmpty
        ? widget.initialEmail.trim()
        : (cachedProfile?.contact?.email?.trim() ?? '');

    _nameController = TextEditingController(text: resolvedName);
    _emailController = TextEditingController(text: rawEmail);

    _initialPhoneE164 = _buildE164Phone(rawMobile, _selectedCountry);
    final displayMobile = _stripLeadingDialCode(rawMobile, _selectedCountry);
    _mobileController = TextEditingController(text: displayMobile);

    _fetchCountries();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nameController.dispose();
    _mobileFocusNode.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<List<CountryItem>> _fetchCountries() async {
    try {
      final res = GetIt.I.isRegistered<GetCountries>()
          ? await GetIt.I.get<GetCountries>()()
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getCountries();
      final data = res.data;
      final list = data?.countries ?? const <CountryItem>[];
      if (!mounted) return list;

      setState(() {
        _countries = list;
        if (!_userSelectedCountry && list.isNotEmpty) {
          final matched = _matchCountryByPhone(
            _initialPhoneE164,
            list,
            fallback: data?.resolveDefaultCountry(),
          );
          _selectedCountry = matched;
          if (_mobileController.text.trim().isEmpty == false &&
              _currentPhoneE164 == _initialPhoneE164) {
            final stripped =
                _stripLeadingDialCode(_initialPhoneE164, _selectedCountry);
            _mobileController.value = TextEditingValue(
              text: stripped,
              selection: TextSelection.collapsed(offset: stripped.length),
            );
          }
        }
      });
      return list;
    } catch (_) {
      return _countries;
    }
  }

  CountryItem _matchCountryByPhone(
    String phoneE164,
    List<CountryItem> countries, {
    CountryItem? fallback,
  }) {
    final trimmed = phoneE164.trim();
    if (trimmed.startsWith('+')) {
      CountryItem? best;
      var bestLen = 0;
      for (final c in countries) {
        final dial = c.dialCode?.trim() ?? '';
        if (dial.isNotEmpty &&
            trimmed.startsWith(dial) &&
            dial.length > bestLen) {
          best = c;
          bestLen = dial.length;
        }
      }
      if (best != null) return best;
    }
    return fallback ?? CountryItem.fallbackUs();
  }

  String _stripLeadingDialCode(String raw, CountryItem country) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final dial = (country.dialCode ?? '+1').trim();
    if (trimmed.startsWith(dial)) {
      return trimmed.substring(dial.length).trim();
    }
    return trimmed;
  }

  String _buildE164Phone(String raw, CountryItem country) {
    final trimmed = raw.trim();
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    if (trimmed.startsWith('+')) return '+$digits';

    final dialDigits =
        (country.dialCode ?? '+1').replaceAll(RegExp(r'\D'), '');
    if (dialDigits.isNotEmpty &&
        country.maxDigits != null &&
        digits.length == dialDigits.length + country.maxDigits! &&
        digits.startsWith(dialDigits)) {
      return '+$digits';
    }
    return '+$dialDigits$digits';
  }

  String get _currentPhoneE164 =>
      _buildE164Phone(_mobileController.text, _selectedCountry);

  String get _activeCountryCode {
    final code = _selectedCountry.code?.trim().toUpperCase();
    return (code != null && code.isNotEmpty) ? code : 'US';
  }

  bool get _isMobileModified {
    final current = _currentPhoneE164;
    if (current.isEmpty) return false;
    return current != _initialPhoneE164;
  }

  bool get _isBusy => _isSavingName || _isSendingOtp || _isVerifyingOtp;

  String get _formattedTime {
    final s = _secondsLeft.toString().padLeft(2, '0');
    return '00:$s';
  }

  void _startTimer(int initialSeconds) {
    _timer?.cancel();
    setState(() {
      _secondsLeft = initialSeconds > 0 ? initialSeconds : 30;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
      }
    });
  }

  String? _validateMobileDigitsError(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Please enter your new mobile number';
    final trimmed = raw.trim();
    if (trimmed.startsWith('+')) {
      final dialDigits =
          (_selectedCountry.dialCode ?? '+1').replaceAll(RegExp(r'\D'), '');
      final localLen = digits.startsWith(dialDigits)
          ? digits.length - dialDigits.length
          : digits.length;
      return _checkDigitBounds(localLen);
    }
    return _checkDigitBounds(digits.length);
  }

  String? _checkDigitBounds(int count) {
    final min = _selectedCountry.minDigits;
    final max = _selectedCountry.maxDigits;
    final countryName = (_selectedCountry.name?.trim().isNotEmpty ?? false)
        ? _selectedCountry.name!.trim()
        : _activeCountryCode;
    if ((min != null && count < min) || (max != null && count > max)) {
      if (min != null && max != null) {
        return min == max
            ? 'Enter $min digits for $countryName'
            : 'Enter $min–$max digits for $countryName';
      }
      if (min != null) return 'Enter at least $min digits for $countryName';
      return 'Enter at most $max digits for $countryName';
    }
    return null;
  }

  void _onMobileEdited(String value) {
    final currentE164 = _buildE164Phone(value, _selectedCountry);
    setState(() {
      _mobileError = null;
      _otpError = null;
      if (currentE164 != _otpSentPhoneE164) {
        _isOtpSent = false;
        _sendOtpData = null;
        _enteredOtp = '';
        _otpResetKey++;
        _sendOtpIdempotencyKey = null;
        _verifyOtpIdempotencyKey = null;
        _timer?.cancel();
      }
      if (currentE164 != _verifiedPhoneE164) {
        _isPhoneVerified = false;
        _phoneVerificationToken = null;
        _verifiedMessage = null;
      }
    });
  }

  Future<void> _openCountryPicker() async {
    final picked = await showModalBottomSheet<CountryItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CountryPickerBottomSheet(
        initialCountries: _countries,
        selectedCountry: _selectedCountry,
        onLoadCountries: _fetchCountries,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _userSelectedCountry = true;
      _selectedCountry = picked;
      _onMobileEdited(_mobileController.text);
    });
  }

  Future<void> _onSendOtpPressed() async {
    final phoneErr = _validateMobileDigitsError(_mobileController.text);
    if (phoneErr != null) {
      setState(() => _mobileError = phoneErr);
      _showErrorToast(phoneErr);
      return;
    }

    final targetE164 = _currentPhoneE164;
    if (targetE164 == _initialPhoneE164) {
      _showErrorToast('Enter a different mobile number to change it');
      return;
    }

    FocusScope.of(context).unfocus();
    final keyUuid = _sendOtpIdempotencyKey ??= ApiService.generateUuidV4();

    setState(() {
      _isSendingOtp = true;
      _mobileError = null;
      _otpError = null;
    });

    try {
      final res = GetIt.I.isRegistered<SendOtp>()
          ? await GetIt.I.get<SendOtp>().invoke(
                phone: targetE164,
                email: '',
                purpose: OtpPurpose.change_phone,
                countryCode: _activeCountryCode,
                idempotencyKey: keyUuid,
              )
          : await OtpRepo(OtpDataSourceImpl()).sendOtp(
              phone: targetE164,
              email: '',
              purpose: OtpPurpose.change_phone,
              countryCode: _activeCountryCode,
              idempotencyKey: keyUuid,
            );
      if (!mounted) return;

      if (res.success == false || res.data == null) {
        final msg = (res.message?.trim().isNotEmpty ?? false)
            ? res.message!.trim()
            : 'Failed to send verification code.';
        setState(() {
          _isSendingOtp = false;
          _mobileError = msg;
        });
        _showErrorToast(msg);
        return;
      }

      setState(() {
        _isSendingOtp = false;
        _isOtpSent = true;
        _sendOtpData = res.data;
        _otpSentPhoneE164 = res.data?.phone ?? targetE164;
        _enteredOtp = '';
        _otpResetKey++;
        _sendOtpIdempotencyKey = null;
        _verifyOtpIdempotencyKey = null;
        _isPhoneVerified = false;
        _phoneVerificationToken = null;
      });
      _startTimer(res.data?.resendInSeconds ?? 30);
      _showSuccessToast(
        res.data?.message ?? 'We sent a 4-digit code to your mobile number.',
      );
    } catch (e) {
      if (!mounted) return;
      final msg = _extractSendOtpError(e);
      setState(() {
        _isSendingOtp = false;
        _mobileError = msg;
      });
      _showErrorToast(msg);
    }
  }

  Future<void> _onVerifyOtpPressed() async {
    if (_enteredOtp.trim().length < 4) {
      const msg = 'Please enter the complete 4-digit code';
      setState(() => _otpError = msg);
      _showErrorToast(msg);
      return;
    }

    final targetE164 = _otpSentPhoneE164 ?? _currentPhoneE164;
    FocusScope.of(context).unfocus();
    final keyUuid = _verifyOtpIdempotencyKey ??= ApiService.generateUuidV4();

    setState(() {
      _isVerifyingOtp = true;
      _otpError = null;
    });

    try {
      final res = GetIt.I.isRegistered<VerifyOtp>()
          ? await GetIt.I.get<VerifyOtp>().invoke(
                phone: targetE164,
                code: _enteredOtp.trim(),
                purpose: OtpPurpose.change_phone,
                countryCode: _activeCountryCode,
                idempotencyKey: keyUuid,
              )
          : await OtpRepo(OtpDataSourceImpl()).verifyOtp(
              phone: targetE164,
              code: _enteredOtp.trim(),
              purpose: OtpPurpose.change_phone,
              countryCode: _activeCountryCode,
              idempotencyKey: keyUuid,
            );
      if (!mounted) return;

      final token = res.data?.verificationToken?.trim() ?? '';
      if (res.success == false ||
          res.data == null ||
          (res.data!.phoneVerified == false) ||
          token.isEmpty) {
        final msg = (res.message?.trim().isNotEmpty ?? false)
            ? res.message!.trim()
            : 'Invalid verification code.';
        setState(() {
          _isVerifyingOtp = false;
          _otpError = msg;
        });
        _showErrorToast(msg);
        return;
      }

      _timer?.cancel();
      setState(() {
        _isVerifyingOtp = false;
        _isOtpSent = false;
        _isPhoneVerified = true;
        _verifiedPhoneE164 = res.data?.phone ?? targetE164;
        _phoneVerificationToken = token;
        _verifiedMessage = res.data?.message ?? 'Your number is verified.';
        _verifyOtpIdempotencyKey = null;
      });
      _showSuccessToast(_verifiedMessage!);
    } catch (e) {
      if (!mounted) return;
      final msg = _extractVerifyOtpError(e);
      setState(() {
        _isVerifyingOtp = false;
        _otpError = msg;
      });
      _showErrorToast(msg);
    }
  }

  Future<void> _onSaveChanges() async {
    final trimmedName = _nameController.text.trim();
    if (trimmedName.isEmpty) {
      setState(() => _nameError = 'Please enter your name');
      _showErrorToast('Please enter your name');
      return;
    }

    if (_isMobileModified && !_isPhoneVerified) {
      _showErrorToast(
        'Please send and verify the 4-digit code for your new mobile number first.',
      );
      return;
    }

    final nameParts = trimmedName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final firstName = nameParts.first;
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    FocusScope.of(context).unfocus();
    final keyUuid = _saveNameIdempotencyKey ??= ApiService.generateUuidV4();

    setState(() {
      _isSavingName = true;
      _nameError = null;
    });

    try {
      final fields = <String, dynamic>{
        'firstName': firstName,
        'lastName': lastName,
      };
      final res = GetIt.I.isRegistered<PatchTechnicianProfile>()
          ? await GetIt.I.get<PatchTechnicianProfile>()(
              fields: fields,
              idempotencyKey: keyUuid,
            )
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .patchProfile(
              fields: fields,
              idempotencyKey: keyUuid,
            );
      if (!mounted) return;

      if (res.success == false || res.data == null) {
        final msg = (res.message?.trim().isNotEmpty ?? false)
            ? res.message!.trim()
            : 'Unable to update profile.';
        setState(() => _isSavingName = false);
        _showErrorToast(msg);
        return;
      }

      if (GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().technicianProfile = res;
      }
      _saveNameIdempotencyKey = null;
      setState(() => _isSavingName = false);
      _showSuccessToast('Profile updated');
      Navigator.of(context).maybePop(res.data?.displayName ?? trimmedName);
    } catch (e) {
      if (!mounted) return;
      final msg = _extractGenericError(e, fallback: 'Unable to update profile.');
      setState(() => _isSavingName = false);
      _showErrorToast(msg);
    }
  }

  String _extractSendOtpError(Object e) {
    if (e is ApiException) {
      if (e.statusCode == 409 || e.code == 'PHONE_IN_USE') {
        return (e.message.trim().isNotEmpty &&
                e.message != 'Something went wrong')
            ? e.message.trim()
            : 'Another account already uses this number.';
      }
      return e.message;
    }
    return _extractGenericError(e, fallback: 'Unable to send code.');
  }

  String _extractVerifyOtpError(Object e) {
    if (e is ApiException) {
      if (e.statusCode == 422 || e.code == 'INVALID_OTP') {
        return (e.message.trim().isNotEmpty &&
                e.message != 'Something went wrong')
            ? e.message.trim()
            : 'Invalid verification code.';
      }
      return e.message;
    }
    return _extractGenericError(e, fallback: 'Unable to verify code.');
  }

  String _extractGenericError(Object e, {required String fallback}) {
    if (e is ApiException) return e.message;
    if (e is HttpException) return e.message;
    if (e is SocketException) return 'Internet not connected';
    return fallback;
  }

  void _showErrorToast(String message) {
    if (!mounted) return;
    if (GetIt.I.isRegistered<ToastService>()) {
      GetIt.I.get<ToastService>().errorToast(context, message);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xffdd5a5a),
          behavior: SnackBarBehavior.floating,
          content: Text(message),
        ),
      );
  }

  void _showSuccessToast(String message) {
    if (!mounted) return;
    if (GetIt.I.isRegistered<ToastService>()) {
      GetIt.I.get<ToastService>().successToast(context, message);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xff87cc6c),
          behavior: SnackBarBehavior.floating,
          content: Text(message),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF7FAFC),
          body: SafeArea(
            child: Column(
              children: [
                /// Header bar with back button and centered title
                TechProfileHeaderBar(
                  title: 'Edit profile',
                  onBack: () => Navigator.of(context).maybePop(),
                ),

                /// Scrollable form content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// 1. Name Field
                        _buildFieldLabel('Name'),
                        8.verticalSpace,
                        _buildTextInputContainer(
                          hasError: _nameError != null,
                          child: TextFormField(
                            controller: _nameController,
                            onChanged: (_) {
                              _saveNameIdempotencyKey = null;
                              if (_nameError != null) {
                                setState(() => _nameError = null);
                              }
                            },
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.darkNavy,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Full name',
                              hintStyle: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 15.sp,
                                color: const Color(0xFF8A99AD),
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 16.h,
                              ),
                            ),
                          ),
                        ),
                        if (_nameError != null)
                          _buildFieldErrorText(_nameError!),
                        20.verticalSpace,

                        /// 2. Mobile Field + Forgot Password-style OTP verification
                        _buildMobileFieldSection(),
                        20.verticalSpace,

                        /// 3. Email Field (read-only)
                        _buildFieldLabel('Email'),
                        8.verticalSpace,
                        _buildTextInputContainer(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 16.h,
                            ),
                            child: Text(
                              _emailController.text.isNotEmpty
                                  ? _emailController.text
                                  : '—',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ),
                        ),
                        20.verticalSpace,

                        /// 4. Info / Warning Callout Banner
                        _buildNoticeBanner(),
                        24.verticalSpace,

                        /// 5. Save Changes Button
                        _buildSaveButton(),
                        24.verticalSpace,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isBusy)
          Container(
            color: const Color(0x33000000),
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryBlue,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMobileFieldSection() {
    final flag = (_selectedCountry.flag?.trim().isNotEmpty ?? false)
        ? _selectedCountry.flag!.trim()
        : '🇺🇸';
    final dialCode = (_selectedCountry.dialCode?.trim().isNotEmpty ?? false)
        ? _selectedCountry.dialCode!.trim()
        : '+1';
    final placeholder =
        (_selectedCountry.formatPlaceholder?.trim().isNotEmpty ?? false)
            ? _selectedCountry.formatPlaceholder!.trim()
            : '(555) 000-0000';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildFieldLabel('Mobile'),
            if (!_isMobileModified)
              GestureDetector(
                onTap: () {
                  _mobileController.clear();
                  _onMobileEdited('');
                  _mobileFocusNode.requestFocus();
                },
                child: Text(
                  'Change',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
          ],
        ),
        8.verticalSpace,
        _buildTextInputContainer(
          hasError: _mobileError != null,
          child: Row(
            children: [
              InkWell(
                onTap: _openCountryPicker,
                borderRadius:
                    BorderRadius.horizontal(left: Radius.circular(26.r)),
                child: Padding(
                  padding: EdgeInsets.only(left: 16.w, right: 8.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(flag, style: TextStyle(fontSize: 18.sp)),
                      6.horizontalSpace,
                      Text(
                        dialCode,
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      2.horizontalSpace,
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18.w,
                        color: AppColors.textGrey,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 22.h,
                color: const Color(0xFFE5ECF4),
              ),
              Expanded(
                child: TextFormField(
                  controller: _mobileController,
                  focusNode: _mobileFocusNode,
                  keyboardType: TextInputType.phone,
                  onChanged: _onMobileEdited,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+()\-\s]')),
                  ],
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: _isMobileModified
                        ? AppColors.darkNavy
                        : AppColors.textGrey,
                  ),
                  decoration: InputDecoration(
                    hintText: placeholder,
                    hintStyle: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.sp,
                      color: const Color(0xFF8A99AD),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 16.h,
                    ),
                  ),
                ),
              ),
              if (_isPhoneVerified &&
                  _verifiedPhoneE164 == _currentPhoneE164 &&
                  _phoneVerificationToken != null)
                Padding(
                  padding: EdgeInsets.only(right: 14.w),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 20.w,
                    color: const Color(0xFF16A34A),
                  ),
                ),
            ],
          ),
        ),
        if (_mobileError != null) _buildFieldErrorText(_mobileError!),

        /// Forgot-Password style Send OTP & Verify 4-digit OTP UI
        if (_isMobileModified && !_isPhoneVerified) ...[
          16.verticalSpace,
          _buildSendOtpButton(),
          if (_isOtpSent) _buildForgotPasswordOtpSection(),
        ],

        /// Verified status card after OTP succeeds
        if (_isPhoneVerified && _phoneVerificationToken != null) ...[
          12.verticalSpace,
          _buildVerifiedBanner(),
        ],
      ],
    );
  }

  /// Send OTP / Resend Countdown button matching ResetPasswordPage
  Widget _buildSendOtpButton() {
    final isWaitingResend = _isOtpSent && _secondsLeft > 0;
    final buttonText = _isOtpSent
        ? (_secondsLeft == 0
            ? 'Send OTP'
            : 'Code sent · resend in $_formattedTime')
        : 'Send OTP';

    return Container(
      width: double.infinity,
      height: 48.h,
      decoration: BoxDecoration(
        color: isWaitingResend ? AppColors.timerButtonBg : AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: isWaitingResend
            ? null
            : const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  offset: Offset(0, 2),
                  blurRadius: 8,
                  spreadRadius: 0,
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isWaitingResend ? null : _onSendOtpPressed,
          borderRadius: BorderRadius.circular(24.r),
          child: Center(
            child: Text(
              buttonText,
              style: isWaitingResend
                  ? AppTypography.timerButtonTextStyle
                  : AppTypography.signInButton,
            ),
          ),
        ),
      ),
    );
  }

  /// 4-digit OTP input section styled like ResetPasswordPage
  Widget _buildForgotPasswordOtpSection() {
    final sectionTitle = (_sendOtpData?.codeSectionTitle?.trim().isNotEmpty ??
            false)
        ? _sendOtpData!.codeSectionTitle!.trim()
        : 'Enter the 4-digit code';
    final instructions = _sendOtpData?.instructions?.trim();
    final devOtp = _sendOtpData?.devOtp?.trim();

    return Column(
      children: [
        24.verticalSpace,
        Center(
          child: Text(
            sectionTitle,
            style: AppTypography.enterFourDigitCodeTitle,
          ),
        ),
        if (instructions != null && instructions.isNotEmpty) ...[
          8.verticalSpace,
          Text(
            instructions,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 12.5.sp,
              color: AppColors.textGrey,
            ),
          ),
        ],
        if (devOtp != null && devOtp.isNotEmpty) ...[
          6.verticalSpace,
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE9F1FE),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              'Test code: $devOtp',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
        ],
        20.verticalSpace,
        OtpInputWidget(
          key: ValueKey(_otpResetKey),
          boxWidth: 48.w,
          boxHeight: 56.h,
          onOtpChanged: (otp) {
            setState(() {
              _enteredOtp = otp;
              _otpError = null;
              _verifyOtpIdempotencyKey = null;
            });
          },
          onCompleted: (otp) {
            setState(() {
              _enteredOtp = otp;
              _otpError = null;
            });
            _onVerifyOtpPressed();
          },
        ),
        if (_otpError != null) ...[
          10.verticalSpace,
          Text(
            _otpError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFDC2626),
            ),
          ),
        ],
        24.verticalSpace,
        Container(
          width: double.infinity,
          height: 48.h,
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                offset: Offset(0, 2),
                blurRadius: 8,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _onVerifyOtpPressed,
              borderRadius: BorderRadius.circular(24.r),
              child: Center(
                child: Text(
                  'Verify →',
                  style: AppTypography.signInButton,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerifiedBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 18.w,
            color: const Color(0xFF15803D),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              _verifiedMessage ?? 'Your number is verified.',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF15803D),
              ),
            ),
          ),
        ],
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

  Widget _buildFieldErrorText(String message) {
    return Padding(
      padding: EdgeInsets.only(top: 6.h, left: 14.w),
      child: Text(
        message,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFFDC2626),
        ),
      ),
    );
  }

  Widget _buildTextInputContainer({
    required Widget child,
    bool hasError = false,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26.r),
        border: hasError
            ? Border.all(color: const Color(0xFFDC2626), width: 1.2)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildNoticeBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF6E8),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Icon(
              Icons.lock_outline_rounded,
              size: 14.w,
              color: const Color(0xFF8A5814),
            ),
          ),
          10.horizontalSpace,
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  color: const Color(0xFF8A5814),
                  height: 1.45,
                ),
                children: const [
                  TextSpan(
                    text:
                        'Your name you can change freely. Your mobile and email you cannot. ',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text:
                        'Both are how we verify it is you and how dispatch reaches you — changing either sends a 4-digit code to the ',
                  ),
                  TextSpan(
                    text: 'new',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: ' address first.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: _isBusy ? null : _onSaveChanges,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: Text(
          'Save changes',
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
