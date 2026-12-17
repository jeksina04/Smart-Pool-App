import '../../../../../domain/model/customer_model/invoice_detail_model.dart';

abstract class InvoiceDetailState {
  const InvoiceDetailState();
}

class InvoiceDetailInitialState extends InvoiceDetailState {
  const InvoiceDetailInitialState();
}

class InvoiceDetailLoadingState extends InvoiceDetailState {
  const InvoiceDetailLoadingState();
}

class InvoiceDetailLoadedState extends InvoiceDetailState {
  final InvoiceDetailData data;
  const InvoiceDetailLoadedState(this.data);
}

class InvoiceDetailErrorState extends InvoiceDetailState {
  final String message;
  const InvoiceDetailErrorState(this.message);
}

class InvoicePdfDownloadingState extends InvoiceDetailState {
  const InvoicePdfDownloadingState();
}

class InvoicePdfDownloadedState extends InvoiceDetailState {
  final List<int> pdfBytes;
  final String fileName;
  const InvoicePdfDownloadedState({required this.pdfBytes, required this.fileName});
}