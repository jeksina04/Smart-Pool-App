import 'dart:async';
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_skeleton/domain/interactor/countries_interactor.dart';
import 'package:flutter_skeleton/domain/model/countries_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/add_customer/widgets/country_picker_bottom_sheet.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:get_it/get_it.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../verify/widgets/otp_input_widget.dart';
import 'bloc/forgot_password_bloc.dart';
import 'bloc/forgot_password_event.dart';
import 'bloc/forgot_password_state.dart';

/// Clean Architecture Reset Password screen with country picker, inline countdown, and OTP verification.
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final NavigationService _navigation = GetIt.I<NavigationService>();
  final ToastService _toast = GetIt.I<ToastService>();
  final TextEditingController _phoneController = TextEditingController();

  List<CountryItem> _countries = const [];
  CountryItem _selectedCountry = CountryItem.fallbackUs();
  bool _userSelectedCountry = false;

  bool _isOtpSent = false;
  int _secondsLeft = 30;
  Timer? _timer;
  String _enteredOtp = '';

  String get _activeCountryCode {
    final code = _selectedCountry.code?.trim().toUpperCase();
    return (code != null && code.isNotEmpty) ? code : 'US';
  }

  @override
  void initState() {
    super.initState();
    _fetchCountries();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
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
        if (!_userSelectedCountry && data != null && list.isNotEmpty) {
          _selectedCountry = data.resolveDefaultCountry();
        }
      });
      return list;
    } catch (_) {
      return _countries;
    }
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

    final changedCountry = picked.code?.trim().toUpperCase() != _activeCountryCode ||
        picked.dialCode?.trim() != _selectedCountry.dialCode?.trim();

    setState(() {
      _userSelectedCountry = true;
      _selectedCountry = picked;
      if (changedCountry && _isOtpSent) {
        _isOtpSent = false;
        _enteredOtp = '';
        _timer?.cancel();
      }
    });
  }

  String? _validateMobileError(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return 'Please enter your mobile number';
    }
    final min = _selectedCountry.minDigits;
    final max = _selectedCountry.maxDigits;
    final countryName = (_selectedCountry.name?.trim().isNotEmpty ?? false)
        ? _selectedCountry.name!.trim()
        : _activeCountryCode;
    if ((min != null && digits.length < min) ||
        (max != null && digits.length > max)) {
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

  void _startTimer([int initialSeconds = 30]) {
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
        setState(() {
          _secondsLeft--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  String get _formattedTime {
    final s = _secondsLeft.toString().padLeft(2, '0');
    return '00:$s';
  }

  void _onSendOtpPressed() {
    final phone = _phoneController.text.trim();
    final err = _validateMobileError(phone);
    if (err != null) {
      _toast.errorToast(context, err);
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordBloc>().add(
          SendOtpEvent(phone, countryCode: _activeCountryCode),
        );
  }

  void _onVerifyPressed() {
    final phone = _phoneController.text.trim();
    final err = _validateMobileError(phone);
    if (err != null) {
      _toast.errorToast(context, err);
      return;
    }
    if (_enteredOtp.length < 4) {
      _toast.errorToast(context, 'Please enter the complete 4-digit code');
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordBloc>().add(
          VerifyOtpEvent(phone, _enteredOtp, countryCode: _activeCountryCode),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordBloc, ForgotPasswordState>(
      listener: (context, state) {
        if (state is OtpSentState) {
          setState(() {
            _isOtpSent = true;
          });
          _startTimer(state.response.data?.resendInSeconds ?? 30);
          final msg = state.response.data?.message?.trim().isNotEmpty == true
              ? state.response.data!.message!.trim()
              : (state.response.message?.trim().isNotEmpty == true
                  ? state.response.message!.trim()
                  : 'OTP Sent');
          _toast.successToast(context, msg);
        } else if (state is OtpVerifiedState) {
          _navigation.push(
            Routes.newPassword,
            arguments: {
              'token': state.verificationToken,
              'phone': state.phone,
            },
          );
        } else if (state is ForgotPasswordError) {
          _toast.errorToast(context, state.message);
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            Scaffold(
              backgroundColor: const Color(0xFFF9FBFE),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      16.verticalSpace,

                      // ── 1. Top Bar Header (Back button + Centered Title) ────────
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _navigation.pop(),
                            child: Container(
                              width: 36.w,
                              height: 36.w,
                              decoration: const BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.cardShadow,
                                    offset: Offset(0, 2),
                                    blurRadius: 8,
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: SvgPicture.asset(
                                AppAssets.icBack,
                                width: 16.w,
                                height: 16.w,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.darkNavy,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                context.getString('reset_password_title'),
                                style: AppTypography.topBarTitle,
                              ),
                            ),
                          ),
                          36.horizontalSpace, // Symmetrical balancing space
                        ],
                      ),
                      20.verticalSpace,

                      // ── 2. Subtitle ─────────────────────────────────────────────
                      Text(
                        context.getString('reset_password_subtitle'),
                        style: AppTypography.welcomeSubtitle,
                      ),
                      24.verticalSpace,

                      // ── 3. Mobile Number Input with Country Picker ─────────────
                      _buildMobileNumberField(context),
                      24.verticalSpace,

                      // ── 4. Send OTP / Countdown Button ──────────────────────────
                      Container(
                        width: double.infinity,
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: _isOtpSent
                              ? AppColors.timerButtonBg
                              : AppColors.primaryBlue,
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: _isOtpSent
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
                            onTap: _isOtpSent
                                ? (_secondsLeft == 0 ? _onSendOtpPressed : null)
                                : _onSendOtpPressed,
                            borderRadius: BorderRadius.circular(24.r),
                            child: Center(
                              child: Text(
                                _isOtpSent
                                    ? (_secondsLeft == 0
                                        ? context.getString('send_otp_button')
                                        : context.getString(
                                            'code_sent_resend_in',
                                            {'time': _formattedTime},
                                          ))
                                    : context.getString('send_otp_button'),
                                style: _isOtpSent
                                    ? (_secondsLeft == 0
                                        ? AppTypography.signInButton
                                        : AppTypography.timerButtonTextStyle)
                                    : AppTypography.signInButton,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // ── 5. Inline OTP Section (Shown when OTP is sent) ──────────
                      if (_isOtpSent) ...[
                        28.verticalSpace,
                        Center(
                          child: Text(
                            context.getString('enter_the_4_digit_code'),
                            style: AppTypography.enterFourDigitCodeTitle,
                          ),
                        ),
                        20.verticalSpace,
                        OtpInputWidget(
                          boxWidth: 48.w,
                          boxHeight: 56.h,
                          onOtpChanged: (otp) {
                            _enteredOtp = otp;
                          },
                          onCompleted: (otp) {
                            _enteredOtp = otp;
                            _onVerifyPressed();
                          },
                        ),
                        28.verticalSpace,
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
                              onTap: _onVerifyPressed,
                              borderRadius: BorderRadius.circular(24.r),
                              child: Center(
                                child: Text(
                                  context.getString('verify_button'),
                                  style: AppTypography.signInButton,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],

                      32.verticalSpace,
                    ],
                  ),
                ),
              ),
            ),

            if (state is ForgotPasswordLoading)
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
      },
    );
  }

  Widget _buildMobileNumberField(BuildContext context) {
    final flag = (_selectedCountry.flag?.trim().isNotEmpty ?? false)
        ? _selectedCountry.flag!.trim()
        : '🌐';
    final dialCode = (_selectedCountry.dialCode?.trim().isNotEmpty ?? false)
        ? _selectedCountry.dialCode!.trim()
        : '+1';
    final placeholder =
        (_selectedCountry.formatPlaceholder?.trim().isNotEmpty ?? false)
            ? _selectedCountry.formatPlaceholder!.trim()
            : context.getString('phone_hint');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.getString('mobile_number_label'),
          style: AppTypography.inputLabel,
        ),
        8.verticalSpace,
        Container(
          width: double.infinity,
          height: 48.h,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(26.r),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                offset: Offset(0, 2),
                blurRadius: 8,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              InkWell(
                onTap: _openCountryPicker,
                borderRadius:
                    BorderRadius.horizontal(left: Radius.circular(26.r)),
                child: Padding(
                  padding: EdgeInsets.only(left: 14.w, right: 8.w),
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
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  cursorColor: AppColors.primaryBlue,
                  inputFormatters: [
                    PhoneDigitsLimitFormatter(
                      maxDigits: _selectedCountry.maxDigits,
                    ),
                  ],
                  onChanged: (_) {
                    if (_isOtpSent) {
                      _timer?.cancel();
                      setState(() {
                        _isOtpSent = false;
                        _enteredOtp = '';
                      });
                    }
                  },
                  style: AppTypography.inputText,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
                    hintText: placeholder,
                    hintStyle: AppTypography.inputHint,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
