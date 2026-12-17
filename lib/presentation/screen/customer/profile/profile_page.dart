import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/profile/bloc/profile_state.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../../service/toast.dart';
import 'bloc/profile_bloc.dart';
import 'bloc/profile_event.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_list_item.dart';
import 'widgets/profile_list_section.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback? onSupportTap;
  final VoidCallback? onNotificationsTap;

  const ProfilePage({super.key, this.onSupportTap, this.onNotificationsTap});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late ProfileBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<ProfileBloc>();
    _bloc.add(const FetchProfileDataEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocConsumer<ProfileBloc, ProfileState>(
            listener: (context, state) {
              if (state is LogoutSuccessState) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  Routes.login,
                      (route) => false,
                );
              } else if (state is ProfileErrorState) {
                GetIt.I.get<ToastService>().errorToast(context, state.message);
              }
            },
            builder: (context, state) {
              if (state is ProfileLoadingState) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryBlue),
                );
              }

              ProfileOverviewData? data;
              if (state is ProfileLoadedState) {
                data = state.overview;
              }

              final profileData = data?.profileData;
              final planData = data?.planData;
              final invoicesData = data?.invoicesData;
              final unreadCount = data?.unreadNotificationsCount ?? 0;

              final name = profileData?.fullName ?? '';
              final address = profileData?.primaryAddress ?? '';
              final planName = planData?.activePlanName ?? '';
              final companyName = profileData?.company?.name ?? '';
              final dueInvoicesCount = invoicesData?.dueCount ?? 0;
              final avatarUrl = profileData?.profile?.avatarUrl;

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    child: Text(
                      context.getString('profile_title'),
                      style: AppTypography.sectionHeader,
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          10.verticalSpace,
                          ProfileHeaderCard(
                            name: name,
                            address: address,
                            plan: planName,
                            avatarUrl: avatarUrl,
                            onEditTap: () async {
                              await Navigator.pushNamed(context, Routes.settings);
                              _bloc.add(const FetchProfileDataEvent());
                            },
                          ),
                          16.verticalSpace,
                          ProfileListSection(items: [
                            ProfileListItem(
                              icon: AppAssets.icShoppingBag,
                              title: context.getString('my_service_company'),
                              subtitle: companyName,
                              onTap: () {
                                Navigator.pushNamed(context, Routes.serviceCompany);
                              },
                            ),
                            ProfileListItem(
                              icon: AppAssets.icDocument,
                              title: context.getString('pool_care_support'),
                              subtitle: context.getString('support_subtitle'),
                              onTap: widget.onSupportTap,
                            ),
                            ProfileListItem(
                              icon: AppAssets.icCreditCard,
                              title: context.getString('invoices_payments'),
                              badgeText: dueInvoicesCount > 0
                                  ? context.getString('items_due', {'count': '$dueInvoicesCount'})
                                  : null,
                              onTap: () async {
                                await Navigator.pushNamed(context, Routes.invoices);
                                _bloc.add(const FetchProfileDataEvent());
                              },
                            ),
                            ProfileListItem(
                              icon: AppAssets.icCreditCard,
                              title: context.getString('payment_methods'),
                              onTap: () async {
                                await Navigator.pushNamed(context, Routes.paymentMethods);
                                _bloc.add(const FetchProfileDataEvent());
                              },
                            ),
                            ProfileListItem(
                              icon: AppAssets.icWrench,
                              title: context.getString('pool_equipment'),
                              onTap: () {
                                Navigator.pushNamed(context, Routes.poolEquipment);
                              },
                            ),
                            ProfileListItem(
                              icon: AppAssets.icStar,
                              title: context.getString('membership_plan'),
                              statusText: planName.replaceAll(' plan', '').replaceAll(' Plan', ''),
                              onTap: () async {
                                await Navigator.pushNamed(context, Routes.myPlan);
                                _bloc.add(const FetchProfileDataEvent());
                              },
                            ),
                          ]),
                          16.verticalSpace,
                          ProfileListSection(items: [
                            ProfileListItem(
                              icon: AppAssets.icBell,
                              title: context.getString('notifications'),
                              badgeText: unreadCount > 0 ? '$unreadCount' : null,
                              onTap: () {
                                widget.onNotificationsTap?.call();
                              },
                            ),
                            ProfileListItem(
                              icon: AppAssets.icLegalDocuments,
                              title: context.getString('legal_documents'),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  Routes.legalAndDocuments,
                                );
                              },
                            ),
                            ProfileListItem(
                              icon: AppAssets.icAlert,
                              title: context.getString('help_support'),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  Routes.helpAndSupport,
                                );
                              },
                            ),
                            ProfileListItem(
                              icon: AppAssets.icSettings,
                              title: context.getString('settings'),
                              onTap: () async {
                                await Navigator.pushNamed(context, Routes.settings);
                                _bloc.add(const FetchProfileDataEvent());
                              },
                            ),
                          ]),
                          16.verticalSpace,
                          _buildLogoutButton(context),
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

  Widget _buildLogoutButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: InkWell(
        onTap: () {
          _bloc.add(const LogoutUserEvent());
        },
        borderRadius: BorderRadius.circular(28.r),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(AppAssets.icLogout, width: 20.w),
            12.horizontalSpace,
            Text(
              context.getString('log_out'),
              style: AppTypography.logOut,
            ),
          ],
        ),
      ),
    );
  }
}