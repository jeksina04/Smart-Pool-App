import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/technician_profile_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import 'bloc/technician_profile_bloc.dart';
import 'bloc/technician_profile_event.dart';
import 'bloc/technician_profile_state.dart';
import 'widgets/cover_technician_card.dart';
import 'widgets/message_office_button.dart';
import 'widgets/message_office_disclaimer.dart';
import 'widgets/technician_profile_header_card.dart';
import 'widgets/technician_stats_card.dart';

class TechnicianProfilePage extends StatefulWidget {
  final String? membershipId;
  final String? name;
  final String? role;
  final String? experience;
  final String? visitsCount;
  final String? lastVisitDate;
  final String? vehicleInfo;
  final String? coverName;
  final String? coverSubtitle;
  final String? companyName;

  const TechnicianProfilePage({
    super.key,
    this.membershipId,
    this.name,
    this.role,
    this.experience,
    this.visitsCount,
    this.lastVisitDate,
    this.vehicleInfo,
    this.coverName,
    this.coverSubtitle,
    this.companyName,
  });

  @override
  State<TechnicianProfilePage> createState() => _TechnicianProfilePageState();
}

class _TechnicianProfilePageState extends State<TechnicianProfilePage> {
  late TechnicianProfileBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<TechnicianProfileBloc>();
    if (widget.membershipId != null && widget.membershipId!.isNotEmpty) {
      _bloc.add(FetchTechnicianProfileEvent(widget.membershipId!));
    }
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final techId = widget.membershipId;

    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: Column(
            children: [
              /// App Bar Header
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
                        context.getString('your_technician'),
                        style: AppTypography.sectionHeader,
                      ),
                    ],
                  ),
                ),
              ),
              8.verticalSpace,

              /// Body Content
              Expanded(
                child: (techId == null || techId.isEmpty)
                    ? _buildContentFromFallback(null)
                    : BlocBuilder<TechnicianProfileBloc, TechnicianProfileState>(
                  builder: (context, state) {
                    if (state is TechnicianProfileLoadingState) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryBlue,
                        ),
                      );
                    }

                    if (state is TechnicianProfileErrorState) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.w),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                state.message,
                                style: AppTypography.infoLabel,
                                textAlign: TextAlign.center,
                              ),
                              16.verticalSpace,
                              ElevatedButton(
                                onPressed: () {
                                  _bloc.add(FetchTechnicianProfileEvent(techId));
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryBlue,
                                ),
                                child: Text(
                                  'Retry',
                                  style: AppTypography.buttonText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    TechnicianProfileData? data;
                    if (state is TechnicianProfileLoadedState) {
                      data = state.response.data;
                    }

                    return _buildContentFromFallback(data);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentFromFallback(TechnicianProfileData? data) {
    final name = data?.name ?? widget.name ?? '';
    final role = data?.roleSubtitle.isNotEmpty == true
        ? data!.roleSubtitle
        : (widget.role ?? context.getString('lead_technician_subtitle', {'company': 'NSP'}));
    final experience = data?.experienceText.isNotEmpty == true
        ? data!.experienceText
        : (widget.experience ?? context.getString('with_company_since', {'company': 'NSP', 'date': 'Mar 2024'}));
    final visitsCount = data?.visitsToYourPool?.toString() ?? widget.visitsCount ?? '0';
    final lastVisitDate = data?.lastVisit?.formattedDate ?? widget.lastVisitDate;
    final lastVisitId = data?.lastVisit?.visitId;
    final vehicleInfo = data?.vehicle?.displayVehicleInfo ?? widget.vehicleInfo;
    final companyName = data?.companyName ?? widget.companyName ?? '';
    final messageNote = data?.messageNote;
    final avatarUrl = data?.avatarUrl;
    final initials = data?.initials;
    final alsoCovers = data?.alsoCovers ?? [];

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          10.verticalSpace,

          /// Technician Profile Top Header Card
          TechnicianProfileHeaderCard(
            name: name,
            role: role,
            experience: experience,
            avatarUrl: avatarUrl,
            initials: initials,
          ),
          16.verticalSpace,

          /// Visits & Vehicle Stats Card
          TechnicianStatsCard(
            visitsCount: visitsCount,
            lastVisitDate: lastVisitDate,
            vehicleInfo: vehicleInfo,
            onLastVisitTap: () {
              if (lastVisitId != null && lastVisitId.isNotEmpty) {
                Navigator.pushNamed(
                  context,
                  Routes.visitDetail,
                  arguments: {
                    'visitId': lastVisitId,
                    'date': lastVisitDate,
                    'desc': '$name · Full clean & balance',
                  },
                );
              }
            },
          ),
          16.verticalSpace,

          /// Cover Technician Card
          if (alsoCovers.isNotEmpty) ...[
            CoverTechnicianCard(
              covers: alsoCovers,
            ),
            16.verticalSpace,
          ],

          /// Office Message Button
          MessageOfficeButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                Routes.dashboard,
                arguments: {
                  'index': 3,
                  'showSupport': true,
                },
              );
            },
          ),
          8.verticalSpace,

          /// Message Disclaimer
          MessageOfficeDisclaimer(
            companyName: companyName,
            technicianName: name.split(' ').first,
            messageNote: messageNote,
          ),
          8.verticalSpace,
        ],
      ),
    );
  }
}