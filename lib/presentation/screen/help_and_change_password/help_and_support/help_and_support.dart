import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

import 'bloc/help_and_support_bloc.dart';
import 'bloc/help_and_support_event.dart';
import 'bloc/help_and_support_state.dart';

import 'widgets/company_contact_card.dart';
import 'widgets/faq_list.dart';
import 'widgets/primary_support_button.dart';
import 'widgets/secondary_support_button.dart';
import 'widgets/stuck_footer.dart';

class HelpAndSupportPage extends StatefulWidget {
  const HelpAndSupportPage({super.key});

  @override
  State<HelpAndSupportPage> createState() => _HelpAndSupportPageState();
}

class _HelpAndSupportPageState extends State<HelpAndSupportPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0,),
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
                        child: Center(
                          child: SvgPicture.asset(
                            AppAssets.icBack,
                            width: 20.w,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    context.getString('help_support_title'),
                    style: AppTypography.sectionHeader,
                  ),
                ],
              ),
            ),

            8.verticalSpace,

            Expanded(
              child: BlocBuilder<HelpAndSupportBloc, HelpAndSupportState>(
                builder: (context, state) {
                  if (state is HelpAndSupportInitialState ||
                      state is HelpAndSupportLoadingState) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryBlue,
                      ),
                    );
                  }

                  if (state is HelpAndSupportErrorState) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: AppTypography.infoLabel,
                            ),
                            16.verticalSpace,
                            ElevatedButton(
                              onPressed: () {
                                context
                                    .read<HelpAndSupportBloc>()
                                    .add(
                                  const FetchHelpAndSupportEvent(),
                                );
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is HelpAndSupportLoadedState) {
                    final contact = state.data.companyContact;

                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h,),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,

                          if (contact != null) ...[
                            CompanyContactCard(
                              contact: contact,
                            ),
                            16.verticalSpace,
                          ],

                          const PrimarySupportButton(),

                          16.verticalSpace,

                          SecondarySupportButtons(
                            phone: contact?.phone,
                            email: contact?.email,
                          ),

                          16.verticalSpace,

                          Text(
                            context.getString('common_questions'),
                            style:
                            AppTypography.quickActionsHeading,
                          ),

                          8.verticalSpace,

                          FAQList(
                            faqs: state.data.faqs ?? const [],
                          ),

                          16.verticalSpace,

                          const StuckFooter(),

                          16.verticalSpace,
                        ],
                      ),
                    );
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
}