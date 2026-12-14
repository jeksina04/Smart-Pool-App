import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/get_visit_detail_use_case.dart';
import 'package:flutter_skeleton/presentation/screen/customer/visit_detail/bloc/visit_detail_state.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/visit_detail_bloc.dart';
import 'bloc/visit_detail_event.dart';
import 'widgets/before_after_photos.dart';
import 'widgets/chemicals_added_card.dart';
import 'widgets/readings_taken_section.dart';
import 'widgets/tasks_completed_card.dart';
import 'widgets/technician_info_card.dart';
import 'widgets/visit_action_buttons.dart';

class VisitDetailPage extends StatefulWidget {
  final Map<String, dynamic> visitData;

  const VisitDetailPage({super.key, required this.visitData});

  @override
  State<VisitDetailPage> createState() => _VisitDetailPageState();
}

class _VisitDetailPageState extends State<VisitDetailPage> {
  late VisitDetailBloc _bloc;
  bool _didRatingChange = false;

  /*void _fetchDetail() {
    final String visitId = widget.visitData['id']?.toString() ??
        widget.visitData['visitId']?.toString() ??
        '';
    if (visitId.isNotEmpty) {
      _bloc.add(FetchVisitDetailEvent(visitId: visitId));
    }
  }

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<VisitDetailBloc>();
    final String visitId = widget.visitData['id']?.toString() ??
        widget.visitData['visitId']?.toString() ??
        '';
    if (visitId.isNotEmpty) {
      _bloc.add(FetchVisitDetailEvent(visitId: visitId));
    }
  }*/

  void _fetchDetail() {
    final String visitId = widget.visitData['visitId']?.toString() ??
        widget.visitData['id']?.toString() ??
        '';
    if (visitId.isNotEmpty) {
      _bloc.add(FetchVisitDetailEvent(visitId: visitId));
    }
  }

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<VisitDetailBloc>();
    final String visitId = widget.visitData['visitId']?.toString() ??
        widget.visitData['id']?.toString() ??
        '';
    if (visitId.isNotEmpty) {
      _bloc.add(FetchVisitDetailEvent(visitId: visitId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final String fallbackDate = widget.visitData['date'] ?? "";
    final String fallbackDesc = widget.visitData['desc'] ?? "";
    final String fallbackTech = fallbackDesc.split(' · ').first;
    final String fallbackTitle = "${fallbackDate.split(' ').take(2).join(' ')} · $fallbackTech";

    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocBuilder<VisitDetailBloc, VisitDetailState>(
            builder: (context, state) {
              if (state is VisitDetailLoadingState) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryBlue),
                );
              } else if (state is VisitDetailErrorState) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(state.message, style: AppTypography.infoLabel),
                      12.verticalSpace,
                      ElevatedButton(
                        onPressed: () {
                          final String visitId = widget.visitData['id']?.toString() ??
                              widget.visitData['visitId']?.toString() ??
                              '';
                          if (visitId.isNotEmpty) {
                            _bloc.add(FetchVisitDetailEvent(visitId: visitId));
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
                        child: Text(context.getString('retry'), style: TextStyle(color: AppColors.white)),
                      ),
                    ],
                  ),
                );
              } else if (state is VisitDetailLoadedState) {
                final data = state.response.data;
                final title = data?.formattedTitle ?? fallbackTitle;
                return _buildBody(context, title, data);
              }
              return _buildBody(context, fallbackTitle, null);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, String title, VisitDetailData? data) {
    final photos = data?.photos ?? [];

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
                  onTap: () => Navigator.pop(context, _didRatingChange),
                  child: Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))
                      ],
                    ),
                    child: SvgPicture.asset(AppAssets.icBack),
                  ),
                ),
              ),
              Text(title, style: AppTypography.sectionHeader),
            ],
          ),
        ),
        8.verticalSpace,
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                10.verticalSpace,
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, Routes.serviceCompany);
                  },
                  child: TechnicianInfoCard(data: data),
                ),
                16.verticalSpace,
                if (photos.isNotEmpty) ...[
                  BeforeAfterPhotos(
                    photos: photos,
                    onPhotoTap: (index) {
                      final formattedPhotos = photos
                          .map((p) => {
                        'label': p.label,
                        'url': p.url ?? p.playbackUrl,
                      })
                          .toList();
                      Navigator.pushNamed(
                        context,
                        Routes.photoViewer,
                        arguments: {
                          'initialIndex': index,
                          'photos': formattedPhotos,
                        },
                      );
                    },
                  ),
                  16.verticalSpace,
                ],
                ReadingsTakenSection(readings: data?.readings ?? []),
                16.verticalSpace,
                TasksCompletedCard(tasks: data?.tasks),
                16.verticalSpace,
                ChemicalsAddedCard(chemicals: data?.chemicalsAdded ?? []),
                if (data?.customerNotes != null && data!.customerNotes!.isNotEmpty) ...[
                  16.verticalSpace,
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: const [
                        BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.getString('technician_note'), style: AppTypography.companyNameText),
                        8.verticalSpace,
                        Text(data.customerNotes!, style: AppTypography.infoLabel),
                      ],
                    ),
                  ),
                ],
                24.verticalSpace,
                VisitActionButtons(
                  data: data,
                  onRefresh: () {
                    _didRatingChange = true;
                    _fetchDetail();
                  },
                ),
                8.verticalSpace,
              ],
            ),
          ),
        ),
      ],
    );
  }
}