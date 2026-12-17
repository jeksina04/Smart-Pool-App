import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/filter_deep_clean/bloc/add_on_detail_state.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../auth/login/bloc/login_state.dart';
import '../add_on_checkout_sheet/add_on_checkout_sheet.dart';
import 'bloc/add_on_detail_bloc.dart';
import 'bloc/add_on_detail_event.dart';
import 'widgets/add_info_banner.dart';
import 'widgets/add_on_header.dart';
import 'widgets/good_to_know_section.dart';
import 'widgets/included_section.dart';

class FilterDeepCleanPage extends StatefulWidget {
  final String? addOnId;

  const FilterDeepCleanPage({
    super.key,
    this.addOnId,
  });

  @override
  State<FilterDeepCleanPage> createState() => _FilterDeepCleanPageState();
}

class _FilterDeepCleanPageState extends State<FilterDeepCleanPage> {
  late AddOnDetailBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<AddOnDetailBloc>();
    if (widget.addOnId != null && widget.addOnId!.isNotEmpty) {
      _bloc.add(FetchAddOnDetailEvent(widget.addOnId!));
    }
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
          child: BlocBuilder<AddOnDetailBloc, AddOnDetailState>(
            builder: (context, state) {
              AddOnDetailData? detailData;
              if (state is AddOnDetailLoadedState) {
                detailData = state.response.data;
              }

              final addOn = detailData?.addOn;
              final title = addOn?.name ?? context.getString('filter_deep_clean');
              final duration = addOn?.durationLabel ?? '';
              final priceStr = addOn?.formattedPrice ?? '';
              final priceInCents = addOn?.priceInCents ?? 0;
              final basePrice = priceInCents / 100.0;
              final includes = addOn?.includes.isNotEmpty == true
                  ? addOn!.includes
                  : [
                "Filter removed, disassembled and deep cleaned",
                "Grids or cartridges inspected for tears",
                "O-rings greased, pressure re-checked",
                "Before and after photos on your record"
              ];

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
                        Text(title, style: AppTypography.sectionHeader),
                      ],
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: state is LoadingState
                        ? const Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,
                          AddOnHeaderCard(
                            title: title,
                            subtitle: context.getString('by_your_technician', {'duration': duration}),
                            price: priceStr,
                          ),
                          16.verticalSpace,
                          IncludedSection(items: includes),
                          16.verticalSpace,
                          const AddOnInfoBanner(),
                          16.verticalSpace,
                          RichText(
                            text: TextSpan(
                              style: AppTypography.disclaimerText,
                              children: [
                                TextSpan(
                                  text: context
                                      .getString('filter_clean_payment_info')
                                      .split('{cardFee}')[0],
                                ),
                                const TextSpan(
                                  text: "2.99%",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkNavy,
                                  ),
                                ),
                                TextSpan(
                                  text: context
                                      .getString('filter_clean_payment_info')
                                      .split('{cardFee}')[1]
                                      .split('{bankFee}')[0],
                                ),
                                const TextSpan(
                                  text: "1%",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkNavy,
                                  ),
                                ),
                                TextSpan(
                                  text: context
                                      .getString('filter_clean_payment_info')
                                      .split('{bankFee}')[1],
                                ),
                              ],
                            ),
                          ),
                          16.verticalSpace,
                          const GoodToKnowSection(),
                          16.verticalSpace,
                          _buildBottomAction(context, priceStr: priceStr, basePrice: basePrice, title: title),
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

  Widget _buildBottomAction(
      BuildContext context, {
        required String priceStr,
        required double basePrice,
        required String title,
      }) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56.h,
          child: ElevatedButton(
            onPressed: () => _showCheckoutSheet(context, basePrice: basePrice, title: title),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.r)),
              elevation: 0,
            ),
            child: Text(context.getString('buy_now', {'price': priceStr}),
              style: AppTypography.signInButton,
            ),
          ),
        ),
        8.verticalSpace,
        // Cancellation notice
        Text(
          context.getString('cancellation_notice'),
          style: AppTypography.dayTitle,
        ),
        16.verticalSpace,
      ],
    );
  }

  void _showCheckoutSheet(
      BuildContext context, {
        required double basePrice,
        required String title,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.90,
          child: AddOnCheckoutSheet(
            serviceTitle: title,
            basePrice: basePrice,
          ),
        );
      },
    );
  }
}