import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/customer_pools_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/pool_equipment_bloc.dart';
import 'bloc/pool_equipment_event.dart';
import 'bloc/pool_equipment_state.dart';
import 'widgets/equipment_list_card.dart';
import 'widgets/pool_details_card.dart';
import 'widgets/report_problem_button.dart';
import 'widgets/warranty_info_banner.dart';

class MyPoolEquipmentPage extends StatefulWidget {
  const MyPoolEquipmentPage({super.key});

  @override
  State<MyPoolEquipmentPage> createState() => _MyPoolEquipmentPageState();
}

class _MyPoolEquipmentPageState extends State<MyPoolEquipmentPage> {
  late PoolEquipmentBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<PoolEquipmentBloc>()
      ..add(FetchPoolEquipmentEvent());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocBuilder<PoolEquipmentBloc, PoolEquipmentState>(
            builder: (context, state) {
              CustomerPoolsData? data;
              if (state is PoolEquipmentLoadedState) {
                data = state.response.data;
              }

              final pool = (data?.pools != null && data!.pools!.isNotEmpty)
                  ? data.pools!.first
                  : null;
              final equipmentList = data?.equipment ?? [];
              final isLoading = state is LoadingState;

              return Column(
                children: [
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
                                  ),
                                ],
                              ),
                              padding: EdgeInsets.all(10.w),
                              child: SvgPicture.asset(AppAssets.icBack),
                            ),
                          ),
                        ),
                        Text(
                          context.getString('my_pool_equipment_title'),
                          style: AppTypography.sectionHeader,
                        ),
                      ],
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: isLoading
                        ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryBlue),
                    )
                        : SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,
                          PoolDetailsCard(pool: pool),
                          16.verticalSpace,
                          Text(
                            context.getString('equipment'),
                            style: AppTypography.quickActionsHeading,
                          ),
                          16.verticalSpace,
                          EquipmentListCard(equipmentList: equipmentList),
                          16.verticalSpace,
                          const WarrantyInfoBanner(),
                          24.verticalSpace,
                          const ReportProblemButton(),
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
      ),
    );
  }
}