import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer_settings_legal/settings/change_email_page.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../../service/toast.dart';
import 'bloc/settings_bloc.dart';
import 'bloc/settings_event.dart';
import 'bloc/settings_state.dart';
import 'change_mobile_page.dart';
import 'widgets/change_name_photo_sheet.dart';
import 'widgets/notification_toggle_item.dart';
import 'widgets/setting_item.dart';
import 'widgets/settings_list_section.dart';
import 'widgets/settings_logout_button.dart';
import 'widgets/user_detail_card.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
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
                        padding: EdgeInsets.all(10.w),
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
                        child: SvgPicture.asset(AppAssets.icBack),
                      ),
                    ),
                  ),
                  Text(
                    context.getString('settings_title'),
                    style: AppTypography.sectionHeader,
                  ),
                ],
              ),
            ),
            8.verticalSpace,
            Expanded(
              child: BlocConsumer<SettingsBloc, SettingsState>(
                listener: (context, state) {
                  if (state is SettingsSuccessMessageState) {
                    GetIt.I.get<ToastService>().successToast(context, state.message);
                  } else if (state is SettingsErrorState) {
                    GetIt.I.get<ToastService>().errorToast(context, state.message);
                  }
                },
                buildWhen: (previous, current) =>
                current is SettingsLoadingState ||
                    current is SettingsErrorState ||
                    current is SettingsLoadedState,
                builder: (context, state) {
                  if (state is SettingsLoadingState) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is SettingsErrorState) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(state.message, style: AppTypography.infoLabel),
                          12.verticalSpace,
                          ElevatedButton(
                            onPressed: () {
                              context.read<SettingsBloc>().add(const FetchSettingsEvent());
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is SettingsLoadedState) {
                    return _buildBody(context, state);
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SettingsLoadedState state) {
    final profile = state.profileData.profile;
    final primaryAddress = state.profileData.primaryAddress;
    final prefs = state.preferences;
    final bloc = context.read<SettingsBloc>();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          10.verticalSpace,
          UserDetailCard(
            name: state.profileData.fullName,
            email: profile?.email ?? '',
            phoneNumber: profile?.phone ?? '',
            avatarUrl: profile?.avatarUrl,
            onTap: () => ChangeNamePhotoSheet.show(
              context: context,
              bloc: bloc,
              currentFirst: profile?.firstName ?? '',
              currentLast: profile?.lastName ?? '',
              avatarUrl: profile?.avatarUrl,
            ),
          ),
          16.verticalSpace,
          SettingsListSection(items: [
              SettingItem(
                icon: AppAssets.icSend,
                title: context.getString('change_email'),
                subtitle: context.getString('change_email_description'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeEmailPage(
                        currentEmail: profile?.email ?? '',
                        bloc: bloc,
                      ),
                    ),
                  );
                },
              ),
              SettingItem(
                icon: AppAssets.icPhone,
                title: context.getString('change_mobile'),
                subtitle: context.getString('change_mobile_description'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeMobilePage(
                        currentPhone: profile?.phone ?? '',
                        bloc: bloc,
                      ),
                    ),
                  );
                },
              ),
            SettingItem(
              icon: AppAssets.icLocation,
              title: context.getString('address_or_pool_location'),
              subtitle: primaryAddress.isNotEmpty ? primaryAddress : 'Address managed by company',
              onTap: () {},
            ),
            SettingItem(
              icon: AppAssets.icChangePassword,
              title: context.getString('change_password'),
              onTap: () => Navigator.pushNamed(context, Routes.changePassword),
            ),
          ]),
          16.verticalSpace,
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.getString('notifications'),
              style: AppTypography.quickActionsHeading,
            ),
          ),
          8.verticalSpace,
          SettingsListSection(items: [
            NotificationToggleItem(
              title: context.getString('visit_reminders'),
              subtitle: context.getString('day_before_a_visit'),
              value: prefs.visitReminders ?? true,
              onChanged: (v) => bloc.add(UpdateNotificationToggleEvent(key: 'visitReminders', value: v)),
            ),
            NotificationToggleItem(
              title: context.getString('technician_on_the_way'),
              subtitle: context.getString('when_your_tech_starts'),
              value: prefs.technicianOnTheWay ?? true,
              onChanged: (v) => bloc.add(UpdateNotificationToggleEvent(key: 'technicianOnTheWay', value: v)),
            ),
            NotificationToggleItem(
              title: context.getString('invoices_and_payments'),
              value: prefs.invoicesAndPayments ?? true,
              onChanged: (v) => bloc.add(UpdateNotificationToggleEvent(key: 'invoicesAndPayments', value: v)),
            ),
            NotificationToggleItem(
              title: context.getString('marketing'),
              value: prefs.marketing ?? false,
              onChanged: (v) => bloc.add(UpdateNotificationToggleEvent(key: 'marketing', value: v)),
            ),
          ]),
          8.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.getString('app_version'), style: AppTypography.infoLabel),
              Text('1.0.0 (build 24)', style: AppTypography.infoLabel),
            ],
          ),
          16.verticalSpace,
          const SettingsLogoutButton(),
          8.verticalSpace,
        ],
      ),
    );
  }
}