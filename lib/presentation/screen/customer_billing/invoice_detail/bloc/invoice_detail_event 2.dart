abstract class InvoiceDetailEvent {
  const InvoiceDetailEvent();
}

class FetchInvoiceDetailEvent extends InvoiceDetailEvent {
  final String invoiceId;
  const FetchInvoiceDetailEvent({required this.invoiceId});
}

class DownloadInvoicePdfEvent extends InvoiceDetailEvent {
  final String invoiceId;
  const DownloadInvoicePdfEvent({required this.invoiceId});
}