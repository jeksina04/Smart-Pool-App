import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../../util/app_assets.dart';
import '../../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';

class ChangeNamePhotoSheet {
  static void show({
    required BuildContext context,
    required SettingsBloc bloc,
    required String currentFirst,
    required String currentLast,
    String? avatarUrl,
  }) {
    final firstCtrl = TextEditingController(text: currentFirst);
    final lastCtrl = TextEditingController(text: currentLast);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.dashboardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 12.h,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20.h,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: Container(
                    width: 36.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.dividerColor,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                12.verticalSpace,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Edit Profile & Photo', style: AppTypography.poolCareSupport),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        width: 32.w,
                        height: 32.w,
                        padding: EdgeInsets.all(8.w),
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(AppAssets.icClose),
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,

                // Avatar Photo preview & picker action
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 72.w,
                      height: 72.w,
                      decoration: const BoxDecoration(
                        color: AppColors.infoBannerBg,
                        shape: BoxShape.circle,
                      ),
                      child: avatarUrl != null && avatarUrl.isNotEmpty
                          ? ClipOval(
                        child: Image.network(
                          avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => SvgPicture.asset(
                            AppAssets.icNavProfile,
                            width: 36.w,
                            height: 36.w,
                            colorFilter: const ColorFilter.mode(
                              AppColors.primaryBlue,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      )
                          : SvgPicture.asset(
                        AppAssets.icNavProfile,
                        width: 36.w,
                        height: 36.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryBlue,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final xFile = await picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 85,
                        );
                        if (xFile != null) {
                          final bytes = await xFile.readAsBytes();
                          bloc.add(UploadProfilePhotoEvent(imageBytes: bytes));
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryBlue,
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(
                          AppAssets.icCamera,
                          height: 14.w,
                          width: 14.w,
                          colorFilter: const ColorFilter.mode(
                            AppColors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                8.verticalSpace,
                Text('Tap camera to change photo', style: AppTypography.infoLabel),
                16.verticalSpace,

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('First Name', style: AppTypography.inputLabel),
                ),
                8.verticalSpace,
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.cardShadow,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: firstCtrl,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),
                ),
                12.verticalSpace,
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Last Name', style: AppTypography.inputLabel),
                ),
                8.verticalSpace,
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.cardShadow,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: lastCtrl,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),
                ),
                20.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  height: 56.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28.r),
                      ),
                    ),
                    onPressed: () {
                      final first = firstCtrl.text.trim();
                      final last = lastCtrl.text.trim();
                      if (first.isEmpty) return;

                      Navigator.pop(ctx);
                      bloc.add(UpdateProfileNameEvent(
                        firstName: first,
                        lastName: last,
                      ));
                    },
                    child: Text('Save Changes', style: AppTypography.signInButton),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}