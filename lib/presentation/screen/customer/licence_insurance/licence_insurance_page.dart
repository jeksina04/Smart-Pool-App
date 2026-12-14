import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/customer_licence_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/licence_insurance_bloc.dart';
import 'bloc/licence_insurance_event.dart';
import 'bloc/licence_insurance_state.dart';
import 'widgets/check_tdlr_button.dart';
import 'widgets/download_certificate_button.dart';
import 'widgets/insurance_section_card.dart';
import 'widgets/licence_header_card.dart';
import 'widgets/licence_info_banner.dart';

class LicenceInsurancePage extends StatefulWidget {
  final String? licenceNumber;
  final String? licenceType;
  final String? companyName;
  final String? issuedBy;
  final String? expiresDate;
  final String? status;
  final String? generalLiability;
  final String? workersComp;
  final String? tdlrUrl;

  const LicenceInsurancePage({
    super.key,
    this.licenceNumber,
    this.licenceType,
    this.companyName,
    this.issuedBy,
    this.expiresDate,
    this.status,
    this.generalLiability,
    this.workersComp,
    this.tdlrUrl,
  });

  @override
  State<LicenceInsurancePage> createState() => _LicenceInsurancePageState();
}

class _LicenceInsurancePageState extends State<LicenceInsurancePage> {
  late LicenceInsuranceBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<LicenceInsuranceBloc>()
      ..add(FetchLicenceInsuranceEvent());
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
          child: Column(
            children: [
              /// Header Bar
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
                        context.getString('licence_and_insurance'),
                        style: AppTypography.sectionHeader,
                      ),
                    ],
                  ),
                ),
              ),
              8.verticalSpace,

              /// Body Content
              Expanded(
                child: BlocBuilder<LicenceInsuranceBloc, LicenceInsuranceState>(
                  builder: (context, state) {
                    if (state is LicenceInsuranceLoadingState) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryBlue,
                        ),
                      );
                    }

                    if (state is LicenceInsuranceErrorState) {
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
                                  _bloc.add(FetchLicenceInsuranceEvent());
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryBlue,
                                ),
                                child: Text(
                                  context.getString('retry'),
                                  style: AppTypography.buttonText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    CustomerLicenceData? data;
                    if (state is LicenceInsuranceLoadedState) {
                      data = state.response.data;
                    }

                    final licence = data?.licence;
                    final companyName = data?.companyName ?? widget.companyName ?? '';
                    final licenceNumber = licence?.number ?? widget.licenceNumber ?? context.getString('no_licence_on_file');
                    final licenceType = licence?.type ?? widget.licenceType ?? '';
                    final issuedBy = licence?.issuedBy ?? widget.issuedBy ?? '';
                    final expiresDate = licence?.formattedExpiresDate.isNotEmpty == true
                        ? licence!.formattedExpiresDate
                        : (widget.expiresDate ?? '');
                    final status = licence?.status ?? widget.status ?? context.getString('current_status');
                    final isExpired = licence?.expired ?? false;
                    final verifyUrl = licence?.verifyUrl ?? widget.tdlrUrl;
                    final certificateUrl = data?.certificateUrl;
                    final disclaimer = data?.disclaimer;
                    final insuranceList = data?.insurance ?? [];

                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,

                          /// Licence Top Details Card
                          LicenceHeaderCard(
                            licenceNumber: licenceNumber,
                            licenceType: licenceType,
                            companyName: companyName,
                            issuedBy: issuedBy,
                            expiresDate: expiresDate,
                            status: status,
                            isExpired: isExpired,
                          ),
                          16.verticalSpace,

                          /// Dynamic Insurance Details Card
                          if (insuranceList.isNotEmpty) ...[
                            InsuranceSectionCard(
                              insuranceList: insuranceList,
                            ),
                            16.verticalSpace,
                          ],

                          /// Verification Info Banner
                          LicenceInfoBanner(
                            companyName: companyName,
                            disclaimer: disclaimer,
                          ),
                          16.verticalSpace,

                          /// External Verification TDLR Button (Hide if null or empty)
                          if (verifyUrl != null && verifyUrl.isNotEmpty) ...[
                            CheckTdlrButton(
                              url: verifyUrl,
                            ),
                            16.verticalSpace,
                          ],

                          /// Download Insurance Certificate Button (Hide if null or empty)
                          if (certificateUrl != null && certificateUrl.isNotEmpty) ...[
                            DownloadCertificateButton(
                              onPressed: () async {
                                final uri = Uri.parse(certificateUrl);
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                                }
                              },
                            ),
                            16.verticalSpace,
                          ],
                          8.verticalSpace,
                        ],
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
}