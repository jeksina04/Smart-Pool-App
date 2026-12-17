import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../data/storage/storage.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../../service/toast.dart';
import 'bloc/delete_account_bloc.dart';
import 'bloc/delete_account_state.dart';
import 'widgets/delete_account_actions.dart';
import 'widgets/delete_account_notice.dart';
import 'widgets/unpaid_balance_notice.dart';
import 'widgets/what_is_deleted_section.dart';
import 'widgets/what_is_kept.dart';

class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      body: SafeArea(
        child: BlocConsumer<DeleteAccountBloc, DeleteAccountState>(
          listener: (context, state) {
            if (state is DeleteAccountSuccessState) {
              // 1. Clear session tokens
              final storage = GetIt.I.get<StorageService>();
              storage.authToken = '';
              storage.refreshToken = '';

              // 2. Show success toast message
              final msg = state.data.message ?? 'Your account has been permanently deleted.';
              GetIt.I.get<ToastService>().successToast(context, msg);

              // 3. Navigate to Sign In / Login
              Navigator.pushNamedAndRemoveUntil(
                context,
                Routes.login,
                    (route) => false,
              );
            } else if (state is DeleteAccountErrorState) {
              final cleanMessage = state.message
                  .replaceAll('HttpException: ', '')
                  .replaceAll('DioException: ', '')
                  .replaceAll('Exception: ', '');
              GetIt.I.get<ToastService>().errorToast(context, cleanMessage);
            }
          },
          builder: (context, state) {
            if (state is DeleteAccountLoadingState) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 36.w,
                            height: 36.w,
                            decoration: const BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.cardShadow,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                )
                              ],
                            ),
                            padding: EdgeInsets.all(10.w),
                            child: SvgPicture.asset(AppAssets.icBack),
                          ),
                        ),
                      ),
                      Text(
                        context.getString('delete_account_title'),
                        style: AppTypography.sectionHeader,
                      ),
                    ],
                  ),
                ),
                8.verticalSpace,

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        10.verticalSpace,
                        const DeleteAccountNotice(),
                        16.verticalSpace,
                        Text(
                          context.getString('what_is_deleted'),
                          style: AppTypography.quickActionsHeading,
                        ),
                        8.verticalSpace,
                        const WhatIsDeletedSection(),
                        16.verticalSpace,
                        Text(
                          context.getString('what_is_kept'),
                          style: AppTypography.quickActionsHeading,
                        ),
                        8.verticalSpace,
                        const WhatIsKept(),
                        16.verticalSpace,
                        const UnpaidBalanceNotice(),
                        16.verticalSpace,
                        const DeleteAccountActions(),
                        8.verticalSpace,
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}