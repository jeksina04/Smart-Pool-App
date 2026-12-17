import '../../../../../domain/model/customer_model/pay_invoice_model.dart';

abstract class PayInvoiceState {
  const PayInvoiceState();
}

class PayInvoiceInitialState extends PayInvoiceState {
  const PayInvoiceInitialState();
}

class PayInvoiceLoadingState extends PayInvoiceState {
  const PayInvoiceLoadingState();
}

class FeeQuoteLoadedState extends PayInvoiceState {
  final InvoiceFeeQuoteData quote;
  const FeeQuoteLoadedState(this.quote);
}

class PayInvoiceSuccessState extends PayInvoiceState {
  final PayInvoiceData response;
  const PayInvoiceSuccessState(this.response);
}

class PayAllQuoteLoadedState extends PayInvoiceState {
  final PayAllQuoteData quote;
  const PayAllQuoteLoadedState(this.quote);
}

class PayAllSuccessState extends PayInvoiceState {
  final PayAllData response;
  const PayAllSuccessState(this.response);
}

class PayInvoiceErrorState extends PayInvoiceState {
  final String message;
  final bool isFeeChanged;
  const PayInvoiceErrorState(this.message, {this.isFeeChanged = false});
}