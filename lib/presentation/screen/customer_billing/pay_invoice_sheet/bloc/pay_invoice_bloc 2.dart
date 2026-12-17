import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer_billing/pay_invoice/get_invoice_fee_quote_use_case.dart';
import '../../../../../domain/use_case/customer_billing/pay_invoice/get_pay_all_quote_use_case.dart';
import '../../../../../domain/use_case/customer_billing/pay_invoice/pay_all_invoices_use_case.dart';
import '../../../../../domain/use_case/customer_billing/pay_invoice/pay_invoice_use_case.dart';
import 'pay_invoice_event.dart';
import 'pay_invoice_state.dart';

class PayInvoiceBloc extends Bloc<PayInvoiceEvent, PayInvoiceState> {
  final GetInvoiceFeeQuoteUseCase _getFeeQuote;
  final PayInvoiceUseCase _payInvoice;
  final GetPayAllQuoteUseCase _getPayAllQuote;
  final PayAllInvoicesUseCase _payAllInvoices;

  PayInvoiceBloc(
      this._getFeeQuote,
      this._payInvoice,
      this._getPayAllQuote,
      this._payAllInvoices,
      ) : super(const PayInvoiceInitialState()) {
    on<FetchFeeQuoteEvent>(_onFetchFeeQuote);
    on<SubmitPayInvoiceEvent>(_onSubmitPayInvoice);
    on<FetchPayAllQuoteEvent>(_onFetchPayAllQuote);
    on<SubmitPayAllEvent>(_onSubmitPayAll);
  }

  Future<void> _onFetchFeeQuote(
      FetchFeeQuoteEvent event,
      Emitter<PayInvoiceState> emit,
      ) async {
    emit(const PayInvoiceLoadingState());

    final result = await _getFeeQuote(
      invoiceId: event.invoiceId,
      paymentMethodId: event.paymentMethodId,
      idempotencyKey: event.idempotencyKey,
    );

    result.fold(
      onFailure: (failure) => emit(PayInvoiceErrorState(failure.message)),
      onSuccess: (res) {
        if (res.data != null) {
          emit(FeeQuoteLoadedState(res.data!));
        } else {
          emit(const PayInvoiceErrorState('Failed to calculate fee.'));
        }
      },
    );
  }

  Future<void> _onSubmitPayInvoice(
      SubmitPayInvoiceEvent event,
      Emitter<PayInvoiceState> emit,
      ) async {
    emit(const PayInvoiceLoadingState());

    final result = await _payInvoice(
      invoiceId: event.invoiceId,
      paymentMethodId: event.paymentMethodId,
      acceptedFeeInCents: event.acceptedFeeInCents,
      idempotencyKey: event.idempotencyKey,
    );

    result.fold(
      onFailure: (failure) => emit(PayInvoiceErrorState(failure.message)),
      onSuccess: (res) {
        if (res.data != null) {
          emit(PayInvoiceSuccessState(res.data!));
        } else {
          emit(const PayInvoiceErrorState('Payment failed.'));
        }
      },
    );
  }

  Future<void> _onFetchPayAllQuote(
      FetchPayAllQuoteEvent event,
      Emitter<PayInvoiceState> emit,
      ) async {
    emit(const PayInvoiceLoadingState());

    final result = await _getPayAllQuote(
      paymentMethodId: event.paymentMethodId,
      idempotencyKey: event.idempotencyKey,
    );

    result.fold(
      onFailure: (failure) => emit(PayInvoiceErrorState(failure.message)),
      onSuccess: (res) {
        if (res.data != null) {
          emit(PayAllQuoteLoadedState(res.data!));
        } else {
          emit(const PayInvoiceErrorState('Failed to quote total amount.'));
        }
      },
    );
  }

  Future<void> _onSubmitPayAll(
      SubmitPayAllEvent event,
      Emitter<PayInvoiceState> emit,
      ) async {
    emit(const PayInvoiceLoadingState());

    final result = await _payAllInvoices(
      paymentMethodId: event.paymentMethodId,
      acceptedFeeInCents: event.acceptedFeeInCents,
      idempotencyKey: event.idempotencyKey,
    );

    result.fold(
      onFailure: (failure) => emit(PayInvoiceErrorState(failure.message)),
      onSuccess: (res) {
        if (res.data != null) {
          emit(PayAllSuccessState(res.data!));
        } else {
          emit(const PayInvoiceErrorState('Payment failed.'));
        }
      },
    );
  }
}