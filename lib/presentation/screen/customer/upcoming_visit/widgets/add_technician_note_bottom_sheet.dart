import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class AddTechnicianNoteBottomSheet {
  static void show({
    required BuildContext context,
    required String currentNote,
    required Function(String note) onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.dashboardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20.r),
        ),
      ),
      builder: (ctx) {
        final noteController = TextEditingController(text: currentNote);

        return Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.getString('add_note_for_technician'),
                style: AppTypography.poolCareSupport,
              ),
              8.verticalSpace,
              Text(
                context.getString('technician_note_description'),
                style: AppTypography.infoLabel,
              ),
              16.verticalSpace,
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: noteController,
                  maxLength: 1000,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: AppColors.white,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                ),
              ),
              16.verticalSpace,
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
                    final note = noteController.text.trim();
                    Navigator.pop(ctx);
                    onSave(note);
                  },
                  child: Text(
                    context.getString('save_note'),
                    style: AppTypography.signInButton,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}