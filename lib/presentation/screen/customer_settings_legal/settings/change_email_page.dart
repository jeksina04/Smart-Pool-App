import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../../data/data_source/remote/settings_remote_data_source.dart';
import '../../../../../domain/interactor/otp_interactor.dart';
import '../../../../../domain/model/otp_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/uuid_util.dart';
import '../../../../util/app_typography.dart';
import 'bloc/settings_bloc.dart';
import 'bloc/settings_event.dart';

// Extracted Sub-Widgets
import 'widgets/change_email_header.dart';
import 'widgets/current_email_banner.dart';
import 'widgets/email_input_section.dart';
import 'widgets/email_otp_input_section.dart';
import 'widgets/change_email_info_card.dart';
import 'widgets/change_email_submit_button.dart';

class ChangeEmailPage extends StatefulWidget {
  final String currentEmail;
  final SettingsBloc bloc;

  const ChangeEmailPage({
    super.key,
    required this.currentEmail,
    required this.bloc,
  });

  @override
  State<ChangeEmailPage> createState() => _ChangeEmailPageState();
}

class _ChangeEmailPageState extends State<ChangeEmailPage> {
  final emailCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  int step = 1;
  bool isLoading = false;
  String? errorMessage;
  String? verificationToken;

  @override
  void dispose() {
    emailCtrl.dispose();
    otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final text = step == 1 ? emailCtrl.text.trim() : otpCtrl.text.trim();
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
          phone: '',
          email: emailCtrl.text.trim(),
          purpose: OtpPurpose.change_email,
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
          phone: '',
          code: otpCtrl.text.trim(),
          purpose: OtpPurpose.change_email,
        );

        verificationToken = verifyRes.data?.verificationToken;
        if (verificationToken == null || verificationToken!.isEmpty) {
          throw Exception('Invalid OTP verification code.');
        }

        final key = UuidUtil.generateV4();
        await settingsDS.saveEmail(
          email: emailCtrl.text.trim(),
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
            const ChangeEmailHeader(),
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
                    CurrentEmailBanner(currentEmail: widget.currentEmail),
                    16.verticalSpace,
                    if (step == 1)
                      EmailInputSection(controller: emailCtrl)
                    else
                      EmailOtpInputSection(controller: otpCtrl),
                    20.verticalSpace,
                    ChangeEmailInfoCard(step: step),
                    24.verticalSpace,
                    ChangeEmailSubmitButton(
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