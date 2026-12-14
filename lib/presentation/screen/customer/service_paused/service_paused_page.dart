import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/service_paused/bloc/service_status_state.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../data/api/api_constants.dart';
import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/service_status_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/service_status_bloc.dart';
import 'bloc/service_status_event.dart';
import 'widgets/company_inactive_info_card.dart';
import 'widgets/service_pause_action_item.dart';
import 'widgets/service_pause_actions_section.dart';

class ServicePausedPage extends StatefulWidget {
  final String? companyName;
  final int? unpaidInvoicesCount;
  final String? latestPayLink;

  const ServicePausedPage({
    super.key,
    this.companyName,
    this.unpaidInvoicesCount,
    this.latestPayLink,
  });

  @override
  State<ServicePausedPage> createState() => _ServicePausedPageState();
}

class _ServicePausedPageState extends State<ServicePausedPage> {
  late ServiceStatusBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<ServiceStatusBloc>()
      ..add(const FetchServiceStatusEvent());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final fallbackCompany = widget.companyName ?? args?['companyName'] ?? 'NSP Pool & Spa Service';
    final fallbackInvoiceCount = widget.unpaidInvoicesCount ?? args?['unpaidInvoicesCount'] ?? 0;
    final fallbackPayLink = widget.latestPayLink ?? args?['latestPayLink'] ?? '';

    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocConsumer<ServiceStatusBloc, ServiceStatusState>(
            listener: (context, state) {},
            builder: (context, state) {
              if (state is LoadingState && state is! SuccessState) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryBlue),
                );
              }

              ServiceStatusData? statusData;
              if (state is ServiceStatusLoadedState) {
                statusData = state.response.data;
              }

              final title = statusData?.title ?? context.getString('service_pause_title');
              final companyName = statusData?.company?.name ?? fallbackCompany;
              final bannerText = statusData?.banner ??
                  context.getString('not_active_at_moment', {'company': companyName});

              final whatHeading = statusData?.whatThisMeans?.heading;
              final whatBody = statusData?.whatThisMeans?.body;

              final outstanding = statusData?.outstanding;
              final actions = statusData?.actions ?? [];

              final invoiceBadge = outstanding?.badge ??
                  (fallbackInvoiceCount > 0 ? '$fallbackInvoiceCount due' : null);
              final payLink = outstanding?.payLink ?? fallbackPayLink;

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
                        Text(title, style: AppTypography.sectionHeader),
                      ],
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        _bloc.add(const FetchServiceStatusEvent());
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            10.verticalSpace,
                            Container(
                              padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
                              decoration: BoxDecoration(
                                color: AppColors.notificationRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(top: 4.h),
                                    child: SvgPicture.asset(
                                      AppAssets.icAlert,
                                      height: 10.w,
                                      colorFilter: const ColorFilter.mode(
                                        AppColors.notificationAlertText, BlendMode.srcIn),
                                    ),
                                  ),
                                  8.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      bannerText,
                                      style: AppTypography.stripText.copyWith(color: AppColors.notificationAlertText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            16.verticalSpace,
                            CompanyInactiveInfoCard(
                              heading: whatHeading,
                              body: whatBody,
                            ),
                            16.verticalSpace,
                            _buildActionsSection(
                              context,
                              actions: actions,
                              companyName: companyName,
                              invoiceBadge: invoiceBadge,
                              payLink: payLink,
                              companyPhone: statusData?.company?.phone,
                              companyEmail: statusData?.company?.email,
                            ),
                            16.verticalSpace,
                          ],
                        ),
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

  Widget _buildActionsSection(
      BuildContext context, {
        required List<StatusActionModel> actions,
        required String companyName,
        String? invoiceBadge,
        required String payLink,
        String? companyPhone,
        String? companyEmail,
      }) {
    final items = <ServicePauseActionItem>[];

    final historyAction = actions.firstWhere((a) => a.key == 'history',
        orElse: () => StatusActionModel(
          key: 'history',
          label: context.getString('view_your_service_history'),
          screen: 'CA12',
        ));

    items.add(ServicePauseActionItem(
      icon: AppAssets.icNavHistory,
      title: historyAction.label ?? context.getString('view_your_service_history'),
      onTap: () {
        Navigator.pushNamed(context, Routes.dashboard, arguments: {'index': 2});
      },
    ));

    final invoiceAction = actions.firstWhere((a) => a.key == 'pay_invoice',
        orElse: () => StatusActionModel(
          key: 'pay_invoice',
          label: context.getString('pay_outstanding_invoice'),
          badge: invoiceBadge,
          enabled: true,
        ));

    items.add(ServicePauseActionItem(
      icon: AppAssets.icCreditCard,
      title: invoiceAction.label ?? context.getString('pay_outstanding_invoice'),
      badgeText: invoiceAction.badge ?? invoiceBadge,
      onTap: invoiceAction.enabled == false
          ? null
          : () {
        if (payLink.isNotEmpty) {
          _launchPayLink(payLink);
        } else {
          Navigator.pushNamed(context, Routes.dashboard, arguments: {'index': 4});
        }
      },
    ));

    final contactAction = actions.firstWhere((a) => a.key == 'contact',
        orElse: () => StatusActionModel(
          key: 'contact',
          label: context.getString('contact_company', {'company': companyName}),
          phone: companyPhone,
          email: companyEmail,
        ));

    final phone = contactAction.phone ?? companyPhone;
    final email = contactAction.email ?? companyEmail;

    items.add(ServicePauseActionItem(
      icon: AppAssets.icPhone,
      title: contactAction.label ?? context.getString('contact_company', {'company': companyName}),
      onTap: () {
        if (phone != null && phone.isNotEmpty) {
          _makeCall(phone);
        } else if (email != null && email.isNotEmpty) {
          _sendEmail(email);
        } else {
          Navigator.pushNamed(context, Routes.serviceCompany);
        }
      },
    ));

    return ServicePauseActionsSection(items: items);
  }

  void _makeCall(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('tel:$clean');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        await launchUrl(uri);
      }
    } catch (_) {}
  }

  void _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        await launchUrl(uri);
      }
    } catch (_) {}
  }

  void _launchPayLink(String payLink) async {
    if (payLink.isEmpty) return;
    final fullUrl = payLink.startsWith('http')
        ? payLink
        : '$baseUrl${payLink.startsWith('/') ? '' : '/'}$payLink';
    final uri = Uri.parse(fullUrl);
    try {
      bool launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(uri, mode: LaunchMode.inAppWebView);
      }
    } catch (_) {}
  }
}