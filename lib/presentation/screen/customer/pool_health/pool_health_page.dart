import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_health/bloc/pool_health_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_health/widgets/latest_readings_card.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_health/widgets/pool_metrics_list.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_health/widgets/pool_score_chart.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_health/widgets/what_this_means_card.dart';
import 'package:flutter_skeleton/presentation/screen/login/bloc/login_state.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/pool_health_model.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import 'bloc/pool_health_state.dart';

class PoolHealthPage extends StatefulWidget {
  const PoolHealthPage({super.key});

  @override
  State<PoolHealthPage> createState() => _PoolHealthPageState();
}

class _PoolHealthPageState extends State<PoolHealthPage> {
  late PoolHealthBloc _poolHealthBloc;

  @override
  void initState() {
    super.initState();
    _poolHealthBloc = GetIt.I.get<PoolHealthBloc>()
      ..add(const FetchPoolHealthEvent());
  }

  @override
  void dispose() {
    _poolHealthBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _poolHealthBloc,
      child: Scaffold(
          backgroundColor: AppColors.dashboardBg,
          body: SafeArea(
              child: BlocBuilder<PoolHealthBloc, PoolHealthState>(
                builder: (context, state) {

                  if (state is PoolHealthLoadingState) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  PoolHealthData? data;
                  if (state is PoolHealthLoadedState) {
                    data = state.response.data;
                  }

                  final bool isNewUser = data?.isNewCustomer ?? true;
                  final num score = data?.score ?? 0;
                  final String status = data?.status ?? '';
                  final breakdown = data?.breakdown;
                  final readings = data?.readings ?? [];
                  final explanation = data?.explanation;

                  return Column(
                    children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    child: SizedBox(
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
                                padding: EdgeInsets.all(10.w),
                                child: SvgPicture.asset(
                                  AppAssets.icBack,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            context.getString('pool_health_title'),
                            style: AppTypography.sectionHeader,
                          ),
                        ],
                      ),
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          children: [
                            10.verticalSpace,

                            /// Circular Score Chart
                            isNewUser
                                ? Text(context.getString('no_water_test_yet'), style: AppTypography.sectionHeader)
                                : PoolScoreChart(score: score.toInt(), status: status),

                            16.verticalSpace,

                            /// Status Banner
                            if (!isNewUser) _buildStatusBanner(context, status),

                            16.verticalSpace,

                            /// Metrics Breakdown (Equipment, Chemistry, etc.)
                            PoolMetricsList(
                              equipmentScore: breakdown?.equipment?.score?.toString() ?? "—",
                              chemistryScore: breakdown?.chemistry?.score?.toString() ?? "—",
                              cleanlinessScore: breakdown?.cleanliness?.score?.toString() ?? "—",
                            ),

                            16.verticalSpace,

                            /// Latest Readings Chips
                            LatestReadingsCard(
                              readings: readings,
                              onReadingTap: () {
                                Navigator.pushNamed(context, Routes.waterTest);
                              },
                            ),

                            16.verticalSpace,

                            /// Educational Explanation
                            if (explanation != null)
                              WhatThisMeansCard(explanation: explanation),

                            8.verticalSpace,
                          ],
                        )),
                  )
                              ],
                            );
                }
              ))),
    );
  }

  Widget _buildStatusBanner(BuildContext context, String status) {
    final bool isGood = status.toLowerCase() == 'good' || status.toLowerCase() == 'everything is in range';
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
      decoration: BoxDecoration(
        color: isGood ? AppColors.statusGreenBg : AppColors.notificationRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            isGood ? AppAssets.icCheck : AppAssets.icAlert,
            width: 16.w,
            height: 16.w,
            colorFilter: ColorFilter.mode(
              isGood ? AppColors.inRangeGreen : AppColors.notificationAlertText,
              BlendMode.srcIn,
            ),
          ),
          8.horizontalSpace,
          Text(
            status.isNotEmpty ? status : context.getString('everything_in_range'),
            style: AppTypography.stripText.copyWith(
              color: isGood ? AppColors.inRangeGreen : AppColors.notificationAlertText,
            ),
          ),
        ],
      ),
    );
  }
}
