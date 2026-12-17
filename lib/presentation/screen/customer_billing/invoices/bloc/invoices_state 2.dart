import '../../../../../domain/model/customer_model/customer_invoices_model.dart';

abstract class InvoicesState {
  const InvoicesState();
}

class InvoicesInitialState extends InvoicesState {
  const InvoicesInitialState();
}

class InvoicesLoadingState extends InvoicesState {
  const InvoicesLoadingState();
}

class InvoicesLoadedState extends InvoicesState {
  final CustomerInvoicesData data;
  const InvoicesLoadedState(this.data);
}

class InvoicesErrorState extends InvoicesState {
  final String message;
  const InvoicesErrorState(this.message);
}