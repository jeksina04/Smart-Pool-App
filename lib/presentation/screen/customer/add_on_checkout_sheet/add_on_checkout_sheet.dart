import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/add_on_checkout_sheet/bloc/add_on_checkout_state.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/toast.dart';
import '../../auth/login/bloc/login_state.dart';
import 'bloc/add_on_checkout_bloc.dart';
import 'bloc/add_on_checkout_event.dart';
import 'widgets/checkout_price_breakdown.dart';
import 'widgets/payment_info_banner.dart';
import 'widgets/payment_method_card.dart';

class AddOnCheckoutSheet extends StatefulWidget {
  final String? addOnId;
  final String? serviceTitle;
  final double? basePrice;

  const AddOnCheckoutSheet({
    super.key,
    this.addOnId,
    this.serviceTitle,
    this.basePrice,
  });

  @override
  State<AddOnCheckoutSheet> createState() => _AddOnCheckoutSheetState();
}

class _AddOnCheckoutSheetState extends State<AddOnCheckoutSheet> {
  late AddOnCheckoutBloc _bloc;
  AddOnQuoteData? _quoteData;

  @override
  void initState() {
    super.initState();
    //_bloc = AddOnCheckoutBloc(GetIt.I.get<Interactor>());
    _bloc = GetIt.I.get<AddOnCheckoutBloc>();
    if (widget.addOnId != null && widget.addOnId!.isNotEmpty) {
      _bloc.add(FetchAddOnQuoteEvent(addOnId: widget.addOnId!));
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
      child: BlocConsumer<AddOnCheckoutBloc, AddOnCheckoutState>(
        listener: (context, state) {
          if (state is AddOnQuoteLoadedState) {
            setState(() {
              _quoteData = state.response.data;
            });
          } else if (state is AddOnOrderSuccessState) {
            final orderData = state.response.data;
            final toastMsg = orderData?.message ?? context.getString('payment_successful');
            GetIt.I.get<ToastService>().successToast(context, toastMsg);
            Navigator.pop(context, true);
          } else if (state is AddOnFeeChangedState) {
            GetIt.I.get<ToastService>().errorToast(context, state.message);
            if (state.newQuote != null) {
              setState(() {
                _quoteData = state.newQuote;
              });
            }
          } else if (state is AddOnRateLimitedState) {
            GetIt.I.get<ToastService>().errorToast(
              context,
              context.getString(state.message),
            );
          } else if (state is AddOnCheckoutErrorState) {
            GetIt.I.get<ToastService>().errorToast(
              context,
              context.getString(state.message),
            );
          }
        },
        builder: (context, state) {
          final isSubmitting = state is LoadingState;
          final totalChargedStr = _quoteData != null
              ? '\$${_quoteData!.chargedAmount.toStringAsFixed(2)}'
              : '\$${(widget.basePrice! * 1.115).toStringAsFixed(2)}';

          return Container(
            decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: 40,
                      offset: Offset(0, 16))
                ]),
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  8.verticalSpace,
                  Container(
                      width: 36.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                          color: AppColors.dividerColor,
                          borderRadius: BorderRadius.circular(2.r))),
                  16.verticalSpace,
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.getString('confirm_and_pay'),
                            style: AppTypography.poolCareSupport),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 36.w,
                            height: 36.w,
                            padding: EdgeInsets.all(12.w),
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
                            child: SvgPicture.asset(AppAssets.icClose),
                          ),
                        ),]
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CheckoutPriceBreakdown(
                            quoteData: _quoteData,
                            fallbackTitle: widget.serviceTitle!,
                            fallbackBasePrice: widget.basePrice!,
                          ),
                          8.verticalSpace,
                          const PaymentMethodCard(),
                          8.verticalSpace,
                          const PaymentInfoBanner(),
                          8.verticalSpace,
                          if (_quoteData?.note != null) ...[
                            Text(
                              _quoteData!.note!,
                              style: AppTypography.infoLabel,
                            ),
                          ],
                          RichText(
                            text: TextSpan(
                              style: AppTypography.disclaimerText,
                              children: [
                                TextSpan(
                                    text: context
                                        .getString('filter_clean_payment_info')
                                        .split('{cardFee}')[0]),
                                const TextSpan(
                                  text: "2.99%",
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkNavy),
                                ),
                                TextSpan(
                                    text: context
                                        .getString('filter_clean_payment_info')
                                        .split('{cardFee}')[1]
                                        .split('{bankFee}')[0]),
                                const TextSpan(
                                  text: "1%",
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkNavy),
                                ),
                                TextSpan(
                                    text: context
                                        .getString('filter_clean_payment_info')
                                        .split('{bankFee}')[1]),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () {
                        if (widget.addOnId != null && widget.addOnId!.isNotEmpty) {
                          _bloc.add(SubmitAddOnOrderEvent(
                            addOnId: widget.addOnId!,
                            acceptedFeeInCents: _quoteData?.feeInCents ?? 0,
                          ));
                        } else {
                          Navigator.pop(context, true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28.r))),
                      child: isSubmitting
                          ? const CircularProgressIndicator(color: AppColors.white)
                          : Text(context.getString('pay', {'price': totalChargedStr}), style: AppTypography.signInButton,),
                    ),
                  ),
                  8.verticalSpace,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}