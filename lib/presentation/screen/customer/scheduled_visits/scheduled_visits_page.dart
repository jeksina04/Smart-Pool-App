import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/scheduled_visits/widgets/unavailable_visit_bottom_sheet.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../custom/custom_bloc_consumer.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/scheduled_visits_bloc.dart';
import 'bloc/scheduled_visits_event.dart';
import 'bloc/scheduled_visits_state.dart';
import 'widgets/coming_up_services.dart';
import 'widgets/next_scheduled_visit_card.dart';

class ScheduledVisitsPage extends StatefulWidget {
  const ScheduledVisitsPage({super.key});

  @override
  State<ScheduledVisitsPage> createState() => _ScheduledVisitsPageState();
}

class _ScheduledVisitsPageState extends State<ScheduledVisitsPage> {
  late final ScheduledVisitsBloc _scheduledVisitsBloc;

  @override
  void initState() {
    super.initState();
    _scheduledVisitsBloc = GetIt.I.get<ScheduledVisitsBloc>()
      ..add(const FetchScheduledVisitsEvent());
  }

  @override
  void dispose() {
    _scheduledVisitsBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ScheduledVisitsBloc>.value(
      value: _scheduledVisitsBloc,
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
                            child: SvgPicture.asset(AppAssets.icBack),
                          ),
                        ),
                      ),
                      Text(
                        context.getString('scheduled_visits_title'),
                        style: AppTypography.sectionHeader,
                      ),
                    ],
                  ),
                ),
              ),
              8.verticalSpace,
              Expanded(
                child: CustomBlocConsumer<ScheduledVisitsBloc, ScheduledVisitsState>(
                  listener: (context, state) {
                    if (state is VisitActionSuccessState) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.toastMessage)),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is LoadingState) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    ScheduledVisitsData? data;
                    if (state is ScheduledVisitsLoadedState) {
                      data = state.response.data;
                    } else if (state is VisitActionSuccessState) {
                      data = state.updatedData.data;
                    }

                    final nextVisit = data?.nextVisit;
                    final comingUpList = data?.comingUp ?? [];
                    final unavailableReasons = data?.unavailableReasons ?? [];
                    final reminderNote = data?.reminderNote ??
                        context.getString('visit_notification_message');

                    return RefreshIndicator(
                      onRefresh: () async {
                        _scheduledVisitsBloc.add(const FetchScheduledVisitsEvent());
                      },
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            10.verticalSpace,
                            if (nextVisit != null)
                              NextScheduledVisitCard(
                                visitId: nextVisit.id,
                                dateTitle: nextVisit.scheduledDate,
                                fullDateTime: '${nextVisit.scheduledDate ?? ''} · ${nextVisit.estimatedArrival ?? ''}',
                                serviceType: nextVisit.displayTitle,
                                technicianName: nextVisit.technicianName,
                                vehicleName: nextVisit.vehicle?.summaryText,
                              ),
                            16.verticalSpace,
                            if (comingUpList.isNotEmpty)
                              ComingUpServices(
                                items: comingUpList.map((visit) {
                                  return {
                                    'id': visit.id,
                                    'date': visit.scheduledDate ?? '',
                                    'desc': visit.displayTitle,
                                    'canMarkNotAvailable': visit.canMarkNotAvailable,
                                    'notAvailable': visit.notAvailable, // Pass notAvailable object containing reason label
                                  };
                                }).toList(),
                                onMarkNotAvailable: (visitId) {
                                  UnavailableVisitBottomSheet.show(
                                    context: context,
                                    visitId: visitId,
                                    reasons: unavailableReasons,
                                    onConfirm: (visitId, reason, note) {
                                      final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
                                      _scheduledVisitsBloc.add(
                                        MarkVisitUnavailableEvent(
                                          visitId: visitId,
                                          reason: reason,
                                          note: note,
                                          idempotencyKey: key,
                                        ),
                                      );
                                    },
                                  );
                                },
                                onUndo: (visitId) {
                                  final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
                                  _scheduledVisitsBloc.add(
                                    MarkVisitAvailableEvent(visitId: visitId, idempotencyKey: key),
                                  );
                                },
                              ),
                            16.verticalSpace,
                            Container(
                              padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
                              decoration: BoxDecoration(
                                color: AppColors.infoBannerBg,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SvgPicture.asset(
                                    AppAssets.icBell,
                                    height: 10.w,
                                    colorFilter: const ColorFilter.mode(
                                      AppColors.infoBannerText,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  8.horizontalSpace,
                                  Expanded(
                                    child: Text(reminderNote, style: AppTypography.stripText),
                                  ),
                                ],
                              ),
                            ),
                            16.verticalSpace,
                            _buildRequestDifferentDay(context),
                            8.verticalSpace,
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestDifferentDay(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, Routes.requestService, arguments: {
            'kind': 'reschedule',
          });
        },
        child: Center(
          child: Text(
            context.getString('request_a_different_day'),
            style: AppTypography.logOut,
          ),
        ),
      ),
    );
  }
}