import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/customer_company_bloc.dart';
import 'bloc/customer_company_event.dart';
import 'bloc/customer_company_state.dart';
import 'widgets/account_details_section.dart';
import 'widgets/company_info_card.dart';
import 'widgets/contact_section.dart';
import 'widgets/other_providers_section.dart';
import 'widgets/technicians_section.dart';

class ServiceCompanyPage extends StatefulWidget {
  const ServiceCompanyPage({super.key});

  @override
  State<ServiceCompanyPage> createState() => _ServiceCompanyPageState();
}

class _ServiceCompanyPageState extends State<ServiceCompanyPage> {
  late CustomerCompanyBloc _companyBloc;

  @override
  void initState() {
    super.initState();
    _companyBloc = GetIt.I.get<CustomerCompanyBloc>()
      ..add(FetchCustomerCompaniesEvent());
  }

  @override
  void dispose() {
    _companyBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _companyBloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocBuilder<CustomerCompanyBloc, CustomerCompanyState>(
            builder: (context, state) {
              if (state is CustomerCompanyLoadingState) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryBlue),
                );
              }

              CustomerCompanyData? companyData;
              if (state is CustomerCompanyLoadedState) {
                companyData = state.response.data;
              }

              final activeCompany = companyData?.activeCompany;
              final companyName = activeCompany?.name ?? 'NSP Pool & Spa Service';
              final showSwitch = companyData?.canSwitchCompany ?? false;
              final hasEnded = (companyData?.endedCompanies?.length ?? 0) > 0;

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
                          context.getString('service_company'),
                          style: AppTypography.sectionHeader,
                        ),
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
                          CompanyInfoCard(company: activeCompany),
                          16.verticalSpace,
                          Text(
                            context.getString('contact'),
                            style: AppTypography.quickActionsHeading,
                          ),
                          12.verticalSpace,
                          ContactSection(company: activeCompany),
                          16.verticalSpace,
                          Text(
                            context.getString('your_technicians'),
                            style: AppTypography.quickActionsHeading,
                          ),
                          16.verticalSpace,
                          TechniciansSection(
                            technicians: activeCompany?.technicians ?? [],
                            companyName: companyName,
                          ),
                          16.verticalSpace,
                          Text(
                            context.getString('your_account_with_them'),
                            style: AppTypography.quickActionsHeading,
                          ),
                          16.verticalSpace,
                          AccountDetailsSection(
                            account: activeCompany?.account,
                            companyName: companyName,
                          ),
                          16.verticalSpace,
                          if (showSwitch || hasEnded) ...[
                            Text(
                              context.getString('other_providers'),
                              style: AppTypography.quickActionsHeading,
                            ),
                            16.verticalSpace,
                            OtherProvidersSection(
                              endedCompanies: companyData?.endedCompanies ?? [],
                              showSwitchCompany: showSwitch,
                            ),
                            16.verticalSpace,
                          ],
                          _buildProblemButton(context, companyName),
                          16.verticalSpace,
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

  Widget _buildProblemButton(BuildContext context, String? companyName) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            Routes.problemWithCompany,
            arguments: companyName ?? '',
          );
        },
        borderRadius: BorderRadius.circular(28.r),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              AppAssets.icAlert,
              width: 20.w,
              colorFilter:
                  ColorFilter.mode(AppColors.darkNavy, BlendMode.srcIn),
            ),
            12.horizontalSpace,
            Text(
              context.getString('problem_with_company'),
              style: AppTypography.logOut,
            ),
          ],
        ),
      ),
    );
  }
}