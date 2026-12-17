import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../util/app_colors.dart';
import '../../../../util/uuid_util.dart';
import '../payment_methods/bloc/payment_methods_bloc.dart';
import '../payment_methods/payment_methods_page.dart';
import 'bloc/pay_invoice_bloc.dart';
import 'bloc/pay_invoice_event.dart';
import 'bloc/pay_invoice_state.dart';
import 'widgets/pay_invoice_footer.dart';
import 'widgets/pay_invoice_header.dart';
import 'widgets/pay_invoice_methods_list.dart';
import 'widgets/pay_invoice_summary.dart';

class PayInvoiceSheet extends StatefulWidget {
  final Map<String, dynamic> invoice;
  final bool isPayAll;

  const PayInvoiceSheet({
    super.key,
    required this.invoice,
    this.isPayAll = false,
  });

  @override
  State<PayInvoiceSheet> createState() => _PayInvoiceSheetState();
}

class _PayInvoiceSheetState extends State<PayInvoiceSheet> {
  int _selectedMethodIndex = 0;
  bool _saveCard = true;
  String? selectedPaymentMethodId;
  int _acceptedFeeInCents = 0;
  String _calculatedTotal = '\$0.00';
  String _calculatedFee = '\$0.00';
  late PayInvoiceBloc _payInvoiceBloc;

  @override
  void initState() {
    super.initState();
    _payInvoiceBloc = GetIt.I.get<PayInvoiceBloc>();
    _calculatedTotal = widget.invoice['amount']?.toString() ?? '\$0.00';
  }

  @override
  void dispose() {
    _payInvoiceBloc.close();
    super.dispose();
  }

  Future<void> _openPaymentMethods() async {
    final selectedId = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => GetIt.I.get<PaymentMethodBloc>(),
          child: PaymentMethodsPage(
            selectionMode: true,
            initialSelectedPaymentMethodId: selectedPaymentMethodId,
          ),
        ),
      ),
    );

    if (!mounted || selectedId == null) return;

    setState(() {
      selectedPaymentMethodId = selectedId;
      _selectedMethodIndex = 0;
    });

    _fetchQuote(selectedId);
  }

  void _fetchQuote(String methodId) {
    final invoiceId = widget.invoice['invoiceId']?.toString() ?? widget.invoice['id']?.toString() ?? '';
    final key = UuidUtil.generateV4();

    if (widget.isPayAll) {
      _payInvoiceBloc.add(FetchPayAllQuoteEvent(
        paymentMethodId: methodId,
        idempotencyKey: key,
      ));
    } else {
      _payInvoiceBloc.add(FetchFeeQuoteEvent(
        invoiceId: invoiceId,
        paymentMethodId: methodId,
        idempotencyKey: key,
      ));
    }
  }

  void _submitPayment() {
    if (selectedPaymentMethodId == null || selectedPaymentMethodId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a saved card.')),
      );
      return;
    }

    final invoiceId = widget.invoice['invoiceId']?.toString() ?? widget.invoice['id']?.toString() ?? '';
    final key = UuidUtil.generateV4();

    if (widget.isPayAll) {
      _payInvoiceBloc.add(SubmitPayAllEvent(
        paymentMethodId: selectedPaymentMethodId!,
        acceptedFeeInCents: _acceptedFeeInCents,
        idempotencyKey: key,
      ));
    } else {
      _payInvoiceBloc.add(SubmitPayInvoiceEvent(
        invoiceId: invoiceId,
        paymentMethodId: selectedPaymentMethodId!,
        acceptedFeeInCents: _acceptedFeeInCents,
        idempotencyKey: key,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _payInvoiceBloc,
      child: BlocConsumer<PayInvoiceBloc, PayInvoiceState>(
        listener: (context, state) {
          if (state is FeeQuoteLoadedState) {
            setState(() {
              _acceptedFeeInCents = state.quote.feeInCents ?? 0;
              _calculatedFee = state.quote.formattedFee;
              _calculatedTotal = state.quote.formattedTotal;
            });
          } else if (state is PayAllQuoteLoadedState) {
            setState(() {
              _acceptedFeeInCents = state.quote.feeInCents ?? 0;
              _calculatedFee = state.quote.formattedFee;
              _calculatedTotal = state.quote.formattedTotal;
            });
          } else if (state is PayInvoiceSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.response.message ?? 'Payment successful!')),
            );
            Navigator.pop(context, true);
          } else if (state is PayAllSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.response.message ?? 'All invoices paid!')),
            );
            Navigator.pop(context, true);
          } else if (state is PayInvoiceErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is PayInvoiceLoadingState;

          return Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.dividerColor,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  8.verticalSpace,
                  PayInvoiceHeader(invoiceId: widget.invoice['id'] ?? ''),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          PayInvoiceMethodsList(
                            selectedIndex: _selectedMethodIndex,
                            onChanged: (index) {
                              setState(() => _selectedMethodIndex = index);
                              if (index == 2) {
                                _openPaymentMethods();
                              }
                            },
                            selectedPaymentMethodId: selectedPaymentMethodId,
                            onSelectSavedCard: _openPaymentMethods,
                          ),
                          8.verticalSpace,
                          PayInvoiceSummary(
                            invoiceId: widget.invoice['id'] ?? '',
                            amount: widget.invoice['amount'] ?? '',
                            fee_added: _calculatedFee,
                            total: _calculatedTotal,
                            isPayAll: widget.isPayAll,
                          ),
                        ],
                      ),
                    ),
                  ),
                  8.verticalSpace,
                  PayInvoiceFooter(
                    saveCard: _saveCard,
                    onSaveCardChanged: (val) => setState(() => _saveCard = val ?? false),
                    totalAmount: _calculatedTotal,
                    isLoading: isLoading,
                    onPay: _submitPayment,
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