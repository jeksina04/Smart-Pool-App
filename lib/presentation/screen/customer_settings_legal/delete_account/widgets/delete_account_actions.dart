import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../bloc/delete_account_bloc.dart';
import '../bloc/delete_account_event.dart';

class DeleteAccountActions extends StatelessWidget {
  const DeleteAccountActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 56.h,
          decoration: BoxDecoration(
            color: AppColors.deleteAccountBg,
            borderRadius: BorderRadius.circular(28.r),
          ),
          child: InkWell(
            onTap: () => _confirmDeleteAccount(context),
            borderRadius: BorderRadius.circular(28.r),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.getString('delete_my_account'),
                  style: AppTypography.signInButton,
                ),
              ],
            ),
          ),
        ),

        16.verticalSpace,

        Container(
          width: double.infinity,
          height: 56.h,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(28.r),
            boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: const Offset(0, 2))]
          ),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(28.r),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.getString('keep_my_account'),
                  style: AppTypography.logOut,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    final bloc = context.read<DeleteAccountBloc>();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.getString('delete_account_title'),
                  style: AppTypography.sectionHeader,
                ),
                12.verticalSpace,
                Text(
                  'Are you sure you want to permanently delete your account? This action cannot be undone.',
                  style: AppTypography.cardTitle.copyWith(color: AppColors.textGrey),
                ),
                24.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(dialogCtx),
                        child: Text(
                          context.getString('keep_my_account') ?? 'Cancel',
                          style: AppTypography.logOut.copyWith(color: AppColors.textGrey),
                        ),
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deleteAccountBg,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        onPressed: () {
                          Navigator.pop(dialogCtx);
                          bloc.add(const SubmitDeleteAccountEvent());
                        },
                        child: Text(
                          'Delete',
                          style: AppTypography.signInButton,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}