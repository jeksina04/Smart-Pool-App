import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/upcoming_visit/widgets/add_technician_note_bottom_sheet.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../custom/custom_bloc_consumer.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/upcoming_visit_bloc.dart';
import 'bloc/upcoming_visit_event.dart';
import 'bloc/upcoming_visit_state.dart';
import 'widgets/add_technician_note_button.dart';
import 'widgets/planned_visit_card.dart';
import 'widgets/request_different_day_button.dart';
import 'widgets/upcoming_visit_header_card.dart';
import 'widgets/upcoming_visit_info_banner.dart';
import 'widgets/who_is_coming_card.dart';

class UpcomingVisitPage extends StatefulWidget {
  final String? visitId;

  const UpcomingVisitPage({super.key, this.visitId});

  @override
  State<UpcomingVisitPage> createState() => _UpcomingVisitPageState();
}

class _UpcomingVisitPageState extends State<UpcomingVisitPage> {
  UpcomingVisitBloc? _upcomingVisitBloc;
  UpcomingVisitData? _visitData;

  @override
  void initState() {
    super.initState();
    if (widget.visitId != null && widget.visitId!.isNotEmpty) {
      _upcomingVisitBloc = GetIt.I.get<UpcomingVisitBloc>()
        ..add(FetchUpcomingVisitDetailEvent(widget.visitId!));
    }
  }

  @override
  void dispose() {
    _upcomingVisitBloc?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UpcomingVisitBloc>.value(
      value: _upcomingVisitBloc!,
      child: CustomBlocConsumer<UpcomingVisitBloc, UpcomingVisitState>(
        listener: (context, state) {
          if (state is VisitNotFoundErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.getString('visit_not_found'))),
            );
            Navigator.pop(context);
          } else if (state is VisitNoteSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            // Re-fetch visit details to reflect updated homeownerNote
            _upcomingVisitBloc?.add(FetchUpcomingVisitDetailEvent(widget.visitId!));
          }
        },
        builder: (context, state) {
          if (state is LoadingState) {
            return const Scaffold(
              backgroundColor: AppColors.dashboardBg,
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is UpcomingVisitLoadedState) {
            _visitData = state.response.data;
          }

          final dateTitle = _visitData?.scheduledDate != null
              ? DateFormat('EEE d MMM').format(DateTime.parse(_visitData!.scheduledDate!))
              : '';
          final window = _visitData?.arrivalWindow ?? _visitData?.estimatedArrival ?? '';
          final fullDateTime = window.isNotEmpty ? '$dateTitle · $window' : dateTitle;

          return Scaffold(
            backgroundColor: AppColors.dashboardBg,
            body: SafeArea(
              child: Column(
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
                              ),
                              padding: EdgeInsets.all(10.w),
                              child: SvgPicture.asset(AppAssets.icBack),
                            ),
                          ),
                        ),
                        Text(dateTitle, style: AppTypography.sectionHeader),
                      ],
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,
                          UpcomingVisitHeaderCard(
                            fullDateTime: fullDateTime,
                            technicianName: _visitData?.technician?.name ?? '',
                          ),
                          16.verticalSpace,
                          PlannedVisitCard(
                            title: _visitData?.planned?.title ?? 'Routine Clean',
                            frequencyTag: _visitData?.planned?.frequency ?? 'Weekly',
                            description: _visitData?.planned?.formattedTasks ?? '',
                          ),
                          16.verticalSpace,
                          GestureDetector(
                            onTap: () {
                              if (_visitData?.technician?.membershipId != null) {
                                Navigator.pushNamed(
                                  context,
                                  Routes.technicianProfile,
                                  arguments: {'membershipId': _visitData!.technician!.membershipId},
                                );
                              }
                            },
                            child: WhoIsComingCard(
                              technicianName: _visitData?.technician?.name ?? '',
                              technicianRole: _visitData?.technician?.displayRoleWithCompany ?? '',
                              vehicleName: _visitData?.vehicle?.summaryText ?? '',
                              vehicleInstruction: context.getString('check_the_plate_of_vehicle'),
                            ),
                          ),
                          if (_visitData?.homeownerNote != null && _visitData!.homeownerNote!.isNotEmpty) ...[
                            16.verticalSpace,
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(context.getString('note_for_technician_label'), style: AppTypography.cardTitle),
                                  8.verticalSpace,
                                  Text(_visitData!.homeownerNote!, style: AppTypography.infoLabel),
                                ],
                              ),
                            ),
                          ],
                          16.verticalSpace,
                          UpcomingVisitInfoBanner(
                            technicianName: _visitData?.technician?.firstName ?? '',
                          ),
                          if (_visitData?.canRequestDifferentDay ?? false) ...[
                            16.verticalSpace,
                            RequestDifferentDayButton(
                              onPressed: () {
                                Navigator.pushNamed(context, Routes.requestService, arguments: {
                                  'kind': 'reschedule',
                                  'visitId': widget.visitId,
                                });
                              },
                            ),
                          ],
                          if (_visitData?.canAddNote ?? false) ...[
                            16.verticalSpace,
                            AddTechnicianNoteButton(
                              onPressed: () {
                                AddTechnicianNoteBottomSheet.show(
                                  context: context,
                                  currentNote: _visitData?.homeownerNote ?? '',
                                  onSave: (note) {
                                    final key = const Uuid().v4();

                                    _upcomingVisitBloc?.add(
                                      UpdateUpcomingVisitNoteEvent(
                                        visitId: widget.visitId!,
                                        note: note,
                                        idempotencyKey: key,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                          8.verticalSpace,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}