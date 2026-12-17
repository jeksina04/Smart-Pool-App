import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../bloc/my_plan_bloc.dart';
import '../bloc/my_plan_event.dart';

class ChangePlanSheet extends StatefulWidget {
  final AvailablePlanModel? selectedPlan;
  final String? changePolicy;
  final int? cancellationNoticeDays;

  const ChangePlanSheet({
    super.key,
    this.selectedPlan,
    this.changePolicy,
    this.cancellationNoticeDays,
  });

  @override
  State<ChangePlanSheet> createState() => _ChangePlanSheetState();
}

class _ChangePlanSheetState extends State<ChangePlanSheet> {
  late final TextEditingController notesController;
  late String? selectedFrequency;

  @override
  void initState() {
    super.initState();

    notesController = TextEditingController();
    selectedFrequency = widget.selectedPlan?.frequency ?? 'weekly';
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedPlan = widget.selectedPlan;
    final policyText = widget.changePolicy ?? '';

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 12.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
                Text(
                  'Request Plan Change',
                  style: AppTypography.poolCareSupport,
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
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
      
            8.verticalSpace,
      
            Text(
              selectedPlan != null
                  ? 'Request to switch to ${selectedPlan.name} plan (${selectedPlan.formattedPrice}). Your pool company will review and confirm.'
                  : 'Submit a plan change or schedule request to your pool company.',
              style: AppTypography.infoLabel,
            ),
      
            16.verticalSpace,
      
            if (selectedPlan == null) ...[
              Text(
                'Desired Frequency',
                style: AppTypography.inputLabel,
              ),
              8.verticalSpace,
      
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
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
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedFrequency,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: 'weekly',
                        child: Text('Weekly'),
                      ),
                      DropdownMenuItem(
                        value: 'biweekly',
                        child: Text('Biweekly / Fortnightly'),
                      ),
                      DropdownMenuItem(
                        value: 'monthly',
                        child: Text('Monthly'),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() {
                        selectedFrequency = val;
                      });
                    },
                  ),
                ),
              ),
      
              16.verticalSpace,
            ],
      
            Text(
              'Notes (optional)',
              style: AppTypography.inputLabel,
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
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'e.g. Winter schedule please.',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
      
            16.verticalSpace,
      
            if (policyText.isNotEmpty)
              Text(
                policyText,
                style: AppTypography.infoLabel,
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
                onPressed: _submitRequest,
                child: Text(
                  'Submit Request',
                  style: AppTypography.signInButton,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitRequest() {
    final notes = notesController.text.trim();
    final frequency =
        widget.selectedPlan?.frequency ?? selectedFrequency;

    if (widget.selectedPlan == null &&
        notes.isEmpty &&
        (frequency == null || frequency.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a frequency or enter notes.'),
        ),
      );
      return;
    }

    final bloc = context.read<MyPlanBloc>();

    Navigator.pop(context);

    bloc.add(
      SubmitPlanChangeRequestEvent(
        desiredPlanId: widget.selectedPlan?.id,
        desiredFrequency: frequency,
        notes: notes.isNotEmpty ? notes : null,
      ),
    );
  }
}
