import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class UnavailableVisitBottomSheet {
  static void show({
    required BuildContext context,
    required String visitId,
    required List<UnavailableReasonModel> reasons,
    required Function(String visitId, String reason, String note) onConfirm,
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
        String? selectedCode;
        final noteController = TextEditingController();
        bool needsNote = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20.w,
                right: 20.w,
                top: 20.h,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.getString('not_available_for_this_visit'),
                    style: AppTypography.poolCareSupport,
                  ),
                  8.verticalSpace,
                  Text(
                    context.getString('let_your_technician_know_so_they_can_skip_stop',),
                    style: AppTypography.infoLabel,
                  ),
                  16.verticalSpace,

                  ...reasons.map((r) {
                    return RadioListTile<String>(
                      title: Text(
                        r.label ?? '',
                        style: AppTypography.cardTitle,
                      ),
                      value: r.code ?? '',
                      groupValue: selectedCode,
                      onChanged: (val) {
                        setModalState(() {
                          selectedCode = val;
                          needsNote = r.needsNote;
                        });
                      },
                    );
                  }),

                  if (needsNote) ...[
                    12.verticalSpace,
                    TextField(
                      controller: noteController,
                      decoration: InputDecoration(
                        labelText: context.getString('add_a_note'),
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                    ),
                  ],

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
                      onPressed: selectedCode == null ||
                          (needsNote &&
                              noteController.text.trim().isEmpty)
                          ? null
                          : () {
                        final reason = selectedCode!;
                        final note = noteController.text.trim();

                        Navigator.pop(ctx);

                        onConfirm(visitId, reason, note);
                      },
                      child: Text(
                        context.getString('confirm'),
                        style: AppTypography.signInButton,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}