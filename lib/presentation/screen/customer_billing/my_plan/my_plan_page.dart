import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer_billing/my_plan/widgets/change_plan_sheet.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/toast.dart';
import 'bloc/my_plan_bloc.dart';
import 'bloc/my_plan_event.dart';
import 'bloc/my_plan_state.dart';
import 'widgets/current_plan_card.dart';
import 'widgets/plan_fee_disclaimer.dart';
import 'widgets/plan_list_item.dart';

class MyPlanPage extends StatelessWidget {
  const MyPlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      body: SafeArea(
        child: Column(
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
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            AppAssets.icBack,
                            width: 20.w,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    context.getString('my_plan_title'),
                    style: AppTypography.sectionHeader,
                  ),
                ],
              ),
            ),
            8.verticalSpace,

            Expanded(
              child: BlocConsumer<MyPlanBloc, MyPlanState>(
                listener: (context, state) {
                  if (state is PlanChangeRequestSuccessState) {
                    GetIt.I.get<ToastService>().successToast(
                      context,
                      state.message,
                    );
                  } else if (state is MyPlanErrorState) {
                    GetIt.I.get<ToastService>().errorToast(
                      context,
                      state.message,
                    );
                  }
                },
                builder: (context, state) {
                  if (state is MyPlanLoadingState ||
                      state is PlanChangeRequestSubmittingState) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is MyPlanErrorState) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(state.message, style: AppTypography.infoLabel),
                          12.verticalSpace,
                          ElevatedButton(
                            onPressed: () {
                              context
                                  .read<MyPlanBloc>()
                                  .add(const FetchMyPlanEvent());
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is MyPlanLoadedState) {
                    return _buildBody(context, state.data);
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CustomerPlanData data) {
    final primaryContract = data.primaryContract;
    final availablePlans = data.availablePlans ?? [];

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          10.verticalSpace,
          CurrentPlanCard(contract: primaryContract),
          16.verticalSpace,
          Text(
            context.getString('change_plan'),
            style: AppTypography.quickActionsHeading,
          ),
          8.verticalSpace,
          _buildPlanList(context, primaryContract, availablePlans, data),
          16.verticalSpace,
          const PlanFeeDisclaimer(),
          16.verticalSpace,
          Center(
            child: TextButton(
              onPressed: () => _showChangePlanSheet(
                context,
                null,
                data.changePolicy,
                data.cancellationNoticeDays,
              ),
              child: Text(
                context.getString('change_plan'),
                style: AppTypography.requestTestText,
              ),
            ),
          ),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildPlanList(
      BuildContext context,
      ContractPlanModel? primaryContract,
      List<AvailablePlanModel> availablePlans,
      CustomerPlanData data,
      ) {
    if (availablePlans.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Text(
          'Contact your pool company to request plan modifications.',
          style: AppTypography.infoLabel,
        ),
      );
    }

    final currentPlanId = primaryContract?.plan?.id;

    return Container(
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
      child: Column(
        children: [
          for (int i = 0; i < availablePlans.length; i++) ...[
            Builder(
              builder: (ctx) {
                final plan = availablePlans[i];
                final isCurrent = plan.id == currentPlanId ||
                    (currentPlanId == null &&
                        plan.name?.toLowerCase() ==
                            primaryContract?.displayName.toLowerCase());

                return PlanListItem(
                  name: plan.name ?? '',
                  description: plan.description ?? '',
                  price: plan.formattedPrice,
                  isCurrent: isCurrent,
                  onTap: () {
                    if (!isCurrent) {
                      _showChangePlanSheet(
                        context,
                        plan,
                        data.changePolicy,
                        data.cancellationNoticeDays,
                      );
                    }
                  },
                );
              },
            ),
            if (i != availablePlans.length - 1)
              const Divider(height: 1, color: AppColors.dividerColor),
          ],
        ],
      ),
    );
  }

  void _showChangePlanSheet(
      BuildContext context,
      AvailablePlanModel? selectedPlan, [
        String? changePolicy,
        int? cancellationNoticeDays,
      ]) {
    // Get Bloc before opening the bottom sheet
    final myPlanBloc = context.read<MyPlanBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.dashboardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.r),
        ),
      ),
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.70,
          child: BlocProvider.value(
            value: myPlanBloc,
            child: ChangePlanSheet(
              selectedPlan: selectedPlan,
              changePolicy: changePolicy,
              cancellationNoticeDays: cancellationNoticeDays,
            ),
          ),
        );
      },
    );
  }
}