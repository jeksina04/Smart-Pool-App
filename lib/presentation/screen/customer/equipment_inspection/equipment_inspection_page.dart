import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../login/bloc/login_state.dart';
import '../equipment_inspection_checkout_sheet/equipment_inspection_checkout_sheet.dart';
import '../filter_deep_clean/bloc/add_on_detail_bloc.dart';
import '../filter_deep_clean/bloc/add_on_detail_event.dart';
import '../filter_deep_clean/bloc/add_on_detail_state.dart';
import 'widgets/equipment_inspection_bottom_action.dart';
import 'widgets/equipment_inspection_header_card.dart';
import 'widgets/equipment_know_section.dart';
import 'widgets/inspection_included_section.dart';
import 'widgets/inspection_info_banner.dart';
import 'widgets/inspection_payment_disclaimer.dart';

class EquipmentInspectionPage extends StatefulWidget {
  final String? addOnId;
  final double basePrice;
  final List<String>? includedItems;
  final String? noticeText;
  final String companyName;
  final double salesTaxRate;
  final double cardFeeRate;

  const EquipmentInspectionPage({
    super.key,
    this.addOnId,
    this.basePrice = 85.00,
    this.includedItems,
    this.noticeText,
    this.companyName = '',
    this.salesTaxRate = 8.25,
    this.cardFeeRate = 2.99,
  });

  @override
  State<EquipmentInspectionPage> createState() => _EquipmentInspectionPageState();
}

class _EquipmentInspectionPageState extends State<EquipmentInspectionPage> {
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
              /*if (state is SuccessState<AddOnDetailResModel>) {
                detailData = state.loginResponse.data;
              }*/

              if (state is AddOnDetailLoadingState) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is AddOnDetailLoadedState) {
                detailData = state.response.data;
              }

              final addOn = detailData?.addOn;
              final title = addOn?.name ?? context.getString('equipment_inspection');
              final duration = addOn?.durationLabel ?? '';
              final priceInCents = addOn?.priceInCents ?? 8500;
              final currentBasePrice = priceInCents / 100.0;
              final priceFormatted = '\$${currentBasePrice.toStringAsFixed(0)}';

              final included = addOn?.includes.isNotEmpty == true
                  ? addOn!.includes
                  : [
                'Pump, filter and heater checked and run through a cycle',
                'Salt cell inspected and cleaned if needed',
                'Timers and automation settings checked',
                'Written report with photos on your record',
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
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,
                          EquipmentInspectionHeaderCard(
                            title: title,
                            subtitle: context.getString('by_your_technician', {'duration': duration}),
                            priceFormatted: priceFormatted
                          ),
                          16.verticalSpace,
                          InspectionIncludedSection(includedItems: included),
                          16.verticalSpace,
                          InspectionInfoBanner(
                            noticeText: context.getString('equipment_inspection_notice'),
                          ),
                          8.verticalSpace,
                          InspectionPaymentDisclaimer(cardFeeRate: widget.cardFeeRate),
                          16.verticalSpace,
                          const EquipmentKnowSection(),
                          16.verticalSpace,
                          EquipmentInspectionBottomAction(
                            priceFormatted: priceFormatted,
                            onBuyPressed: () => showCheckoutSheet(
                              context,
                              serviceTitle: title,
                              basePrice: currentBasePrice,
                            ),
                          ),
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

  void showCheckoutSheet(
      BuildContext context, {
        required String serviceTitle,
        required double basePrice,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.90,
          child: EquipmentInspectionCheckoutSheet(
            serviceTitle: serviceTitle,
            basePrice: basePrice,
            salesTaxRate: widget.salesTaxRate,
            cardFeeRate: widget.cardFeeRate,
            companyName: widget.companyName,
          ),
        );
      },
    );
  }
}