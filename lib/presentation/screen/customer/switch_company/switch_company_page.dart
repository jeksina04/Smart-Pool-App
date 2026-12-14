import 'dart:math';
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/switch_company/bloc/switch_company_state.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/switch_company_bloc.dart';
import 'bloc/switch_company_event.dart';
import 'widgets/company_card_container.dart';
import 'widgets/company_list_item.dart';
import 'widgets/info_banner.dart';
import 'widgets/switch_company_header.dart';

class SwitchCompanyPage extends StatefulWidget {
  const SwitchCompanyPage({super.key});

  @override
  State<SwitchCompanyPage> createState() => _SwitchCompanyPageState();
}

class _SwitchCompanyPageState extends State<SwitchCompanyPage> {
  late SwitchCompanyBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<SwitchCompanyBloc>()
      ..add(FetchCompaniesEvent());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  String _generateUuidV4() {
    final Random random = Random.secure();
    final List<int> values = List<int>.generate(16, (_) => random.nextInt(256));
    values[6] = (values[6] & 0x0f) | 0x40;
    values[8] = (values[8] & 0x3f) | 0x80;
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) buffer.write('-');
      buffer.write(values[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  String _buildLinkedSubtitle(CompanyDetailModel comp) {
    final parts = <String>[];
    if (comp.serviceAddress != null && comp.serviceAddress!.isNotEmpty) {
      parts.add(comp.serviceAddress!);
    }
    if (comp.frequency != null && comp.frequency!.isNotEmpty) {
      parts.add(comp.frequency!);
    }
    if (comp.invoicesDue != null && comp.invoicesDue! > 0) {
      parts.add('${comp.invoicesDue} invoice${comp.invoicesDue == 1 ? '' : 's'} due');
    } else {
      parts.add('no balance');
    }
    return parts.join(' · ');
  }

  String _buildEndedSubtitle(CompanyDetailModel comp) {
    if (comp.endedAt != null && comp.endedAt!.isNotEmpty) {
      try {
        final dt = DateTime.parse(comp.endedAt!).toLocal();
        final months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        return 'Until ${months[dt.month - 1]} ${dt.year} · history only';
      } catch (_) {}
    }
    return 'History only';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocConsumer<SwitchCompanyBloc, SwitchCompanyState>(
            listener: (context, state) {
              if (state is CompanySwitchedState) {
                // Navigate to Home (CA6) and clear backstack on successful switch
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  Routes.dashboard,
                      (route) => false,
                  arguments: 0,
                );
              } else if (state is SwitchCompanyErrorState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.notificationRed,
                  ),
                );
              }
            },
            builder: (context, state) {
              CustomerCompanyData? companyData;
              if (state is CustomerCompaniesLoadedState) {
                companyData = state.response.data;
              }

              final linkedCompanies = companyData?.linkedCompanies ?? [];
              final endedCompanies = companyData?.endedCompanies ?? [];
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
                              ),
                              padding: EdgeInsets.all(10.w),
                              child: SvgPicture.asset(AppAssets.icBack),
                            ),
                          ),
                        ),
                        Text(
                          context.getString('switch_company_title'),
                          style: AppTypography.sectionHeader,
                        ),
                      ],
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: isLoading
                        ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryBlue,
                      ),
                    )
                        : SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,
                          const SwitchCompanyHeader(),
                          16.verticalSpace,

                          /// Active Providers
                          if (linkedCompanies.isNotEmpty) ...[
                            CompanyCardContainer(
                              children: linkedCompanies.map((comp) {
                                final isCurrent = comp.isCurrent ?? false;

                                return CompanyListItem(
                                  id: comp.id ?? '',
                                  name: comp.name ?? '',
                                  initials: comp.companyInitials,
                                  logoUrl: comp.logoUrl,
                                  subtitle: _buildLinkedSubtitle(comp),
                                  brandColor: isCurrent
                                      ? AppColors.primaryBlue
                                      : AppColors.statusGreen,
                                  isSelected: isCurrent,
                                  onTap: (selectedCompanyId) {
                                    if (!isCurrent && selectedCompanyId.isNotEmpty) {
                                      _bloc.add(
                                        SwitchCompanySubmitEvent(
                                          selectedCompanyId,
                                          idempotencyKey: _generateUuidV4(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              }).toList(),
                            ),
                            16.verticalSpace,
                          ],

                          /// Ended Providers Section
                          if (endedCompanies.isNotEmpty) ...[
                            Text(
                              context.getString('ended'),
                              style: AppTypography.quickActionsHeading,
                            ),
                            16.verticalSpace,
                            CompanyCardContainer(
                              children: endedCompanies.map((comp) {
                                return CompanyListItem(
                                  id: comp.id ?? '',
                                  name: comp.name ?? context.getString('ended_company'),
                                  initials: comp.companyInitials,
                                  logoUrl: comp.logoUrl,
                                  subtitle: _buildEndedSubtitle(comp),
                                  brandColor: AppColors.textGrey,
                                  isSelected: false,
                                  onTap: (_) {
                                    // Navigate to History (Dashboard Index 2)
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      Routes.dashboard,
                                          (route) => false,
                                      arguments: 2,
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                            16.verticalSpace,
                          ],

                          const InfoBanner(),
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