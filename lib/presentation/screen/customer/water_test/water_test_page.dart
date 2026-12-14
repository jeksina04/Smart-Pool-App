import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/water_test/widgets/latest_reading_summary_card.dart';
import 'package:flutter_skeleton/presentation/screen/customer/water_test/widgets/reading_chart_card.dart';
import 'package:flutter_skeleton/presentation/screen/customer/water_test/widgets/test_history_list.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/water_test_history_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/water_test_bloc.dart';
import 'bloc/water_test_event.dart';
import 'bloc/water_test_state.dart';

class WaterTestPage extends StatefulWidget {
  final String firstMetric;
  const WaterTestPage({super.key, this.firstMetric = 'ph_level'});

  @override
  State<WaterTestPage> createState() => _WaterTestPageState();
}

class _WaterTestPageState extends State<WaterTestPage> {
  late WaterTestBloc _waterTestBloc;

  @override
  void initState() {
    super.initState();
    _waterTestBloc = GetIt.I.get<WaterTestBloc>()
      ..add(const FetchWaterTestHistoryEvent(weeks: 8));
  }

  @override
  void dispose() {
    _waterTestBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _waterTestBloc,
      child: Scaffold(
          backgroundColor: AppColors.dashboardBg,
          body: SafeArea(
              child: Column(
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
                        context.getString('water_test_title'),
                        style: AppTypography.sectionHeader,
                      ),
                    ],
                  ),
                ),
              ),
              8.verticalSpace,
              Expanded(
                child: BlocBuilder<WaterTestBloc, WaterTestState>(
                  builder: (context, state) {
                    if (state is WaterTestLoadingState) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is WaterTestErrorState) {
                      return Center(
                        child: Text(
                          state.message,
                          style: AppTypography.sectionHeader.copyWith(color: AppColors.notificationRed),
                        ),
                      );
                    }

                    List<WaterTestHistoryItem> history = [];
                    if (state is WaterTestLoadedState) {
                      history = state.response.data?.history ?? [];
                    }

                    final latestItem = history.isNotEmpty ? history.first : null;

                    /// Sort history chronologically (Oldest Date -> Newest Date) for Left-to-Right sparkline graph
                    final sortedHistory = List<WaterTestHistoryItem>.from(history);
                    sortedHistory.sort((a, b) {
                      if (a.date == null || b.date == null) return 0;
                      try {
                        return DateTime.parse(a.date!).compareTo(DateTime.parse(b.date!));
                      } catch (_) {
                        return 0;
                      }
                    });

                    final chlorinePoints = sortedHistory
                        .where((e) => e.values?.freeChlorine != null)
                        .map((e) => (e.values!.freeChlorine!).toDouble())
                        .toList();

                    final phPoints = sortedHistory
                        .where((e) => e.values?.ph != null)
                        .map((e) => (e.values!.ph!).toDouble())
                        .toList();

                    final finalChlorinePoints = chlorinePoints.length >= 2
                        ? chlorinePoints
                        : <double>[];

                    final finalPhPoints = phPoints.length >= 2
                        ? phPoints
                        : <double>[];


                    return SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          children: [
                            10.verticalSpace,

                            /// Latest Readings Chips
                            LatestReadingSummaryCard(latestItem: latestItem,),

                            8.verticalSpace,

                            /// Selected Metric Chart First
                            if (widget.firstMetric == 'chlorine_level') ...[
                              ReadingChartCard(
                                title: context.getString('chlorine_last_8_weeks'),
                                lineColor: AppColors.chlorineChartColor,
                                dataPoints: finalChlorinePoints
                              ),
                              8.verticalSpace,
                              ReadingChartCard(
                                title: context.getString('ph_last_8_weeks'),
                                lineColor: AppColors.profileActive,
                                dataPoints: finalPhPoints
                              ),
                            ] else ...[
                              ReadingChartCard(
                                title: context.getString('ph_last_8_weeks'),
                                lineColor: AppColors.profileActive,
                                dataPoints: finalPhPoints
                              ),
                              8.verticalSpace,
                              ReadingChartCard(
                                title: context.getString('chlorine_last_8_weeks'),
                                lineColor: AppColors.chlorineChartColor,
                                dataPoints: finalChlorinePoints
                              ),
                            ],

                            16.verticalSpace,

                            /// Test History List Section
                            TestHistoryList(historyList: history,),

                            16.verticalSpace,

                            /// Request Test Button
                            _buildRequestTestButton(context),

                            8.verticalSpace,
                          ],
                        ));
                  }
                ),
              )
            ],
          ))),
    );
  }

  /// Builds a white rounded button for the Log Out action
  Widget _buildRequestTestButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            Routes.requestService,
            arguments: {'kind': 'water_test'},
          );
        },
        borderRadius: BorderRadius.circular(28.r),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.getString('request_a_test'),
              style: AppTypography.requestTestText,
            ),
          ],
        ),
      ),
    );
  }
}
