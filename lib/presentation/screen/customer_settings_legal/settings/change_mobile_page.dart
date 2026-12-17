import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../../../data/data_source/remote/settings_remote_data_source.dart';
import '../../../../../../domain/interactor/otp_interactor.dart';
import '../../../../../../domain/model/otp_model.dart';
import '../../../../../../util/app_colors.dart';
import '../../../../../../util/uuid_util.dart';
import '../../../../util/app_typography.dart';
import 'bloc/settings_bloc.dart';
import 'bloc/settings_event.dart';

import 'widgets/change_mobile_header.dart';
import 'widgets/current_phone_banner.dart';
import 'widgets/phone_input_section.dart';
import 'widgets/otp_input_section.dart';
import 'widgets/change_mobile_info_card.dart';
import 'widgets/change_mobile_submit_button.dart';

class ChangeMobilePage extends StatefulWidget {
  final String currentPhone;
  final SettingsBloc bloc;

  const ChangeMobilePage({
    super.key,
    required this.currentPhone,
    required this.bloc,
  });

  @override
  State<ChangeMobilePage> createState() => _ChangeMobilePageState();
}

class _ChangeMobilePageState extends State<ChangeMobilePage> {
  final phoneCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  int step = 1;
  bool isLoading = false;
  String? errorMessage;
  String? verificationToken;

  @override
  void dispose() {
    phoneCtrl.dispose();
    otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final text = step == 1 ? phoneCtrl.text.trim() : otpCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final sendOtpUseCase = GetIt.I.get<SendOtp>();
    final verifyOtpUseCase = GetIt.I.get<VerifyOtp>();
    final settingsDS = GetIt.I.get<SettingsRemoteDataSource>();

    try {
      if (step == 1) {
        final res = await sendOtpUseCase.invoke(
          phone: phoneCtrl.text.trim(),
          email: '',
          purpose: OtpPurpose.change_phone,
        );

        setState(() {
          step = 2;
          isLoading = false;
        });

        if (res.data?.devOtp != null && res.data!.devOtp!.isNotEmpty) {
          otpCtrl.text = res.data!.devOtp!;
        }
      } else {
        final verifyRes = await verifyOtpUseCase.invoke(
          phone: phoneCtrl.text.trim(),
          code: otpCtrl.text.trim(),
          purpose: OtpPurpose.change_phone,
        );

        verificationToken = verifyRes.data?.verificationToken;
        if (verificationToken == null || verificationToken!.isEmpty) {
          throw Exception('Invalid OTP verification code.');
        }

        final key = UuidUtil.generateV4();
        await settingsDS.savePhone(
          phone: phoneCtrl.text.trim(),
          countryCode: 'US',
          verificationToken: verificationToken!,
          idempotencyKey: key,
        );

        Navigator.pop(context);
        widget.bloc.add(const FetchSettingsEvent());
      }
    } catch (e) {
      final errorMsg = e is HttpException ? e.message : e.toString().replaceAll('Exception: ', '');
      setState(() {
        isLoading = false;
        errorMessage = errorMsg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      body: SafeArea(
        child: Column(
          children: [
            const ChangeMobileHeader(),
            16.verticalSpace,
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (errorMessage != null) ...[
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: AppColors.deleteAccountBg.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColors.deleteAccountBg),
                        ),
                        child: Text(
                          errorMessage!,
                          style: AppTypography.infoLabel.copyWith(color: AppColors.deleteAccountBg),
                        ),
                      ),
                      16.verticalSpace,
                    ],
                    CurrentPhoneBanner(currentPhone: widget.currentPhone),
                    16.verticalSpace,
                    if (step == 1)
                      PhoneInputSection(controller: phoneCtrl)
                    else
                      OtpInputSection(controller: otpCtrl),
                    20.verticalSpace,
                    ChangeMobileInfoCard(step: step),
                    24.verticalSpace,
                    ChangeMobileSubmitButton(
                      step: step,
                      isLoading: isLoading,
                      onPressed: _handleSubmit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}