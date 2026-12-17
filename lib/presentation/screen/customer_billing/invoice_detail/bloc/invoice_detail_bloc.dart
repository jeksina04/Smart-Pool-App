import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer_billing/invoice_detail/download_invoice_pdf_use_case.dart';
import '../../../../../domain/use_case/customer_billing/invoice_detail/get_invoice_detail_use_case.dart';
import 'invoice_detail_event.dart';
import 'invoice_detail_state.dart';

class InvoiceDetailBloc extends Bloc<InvoiceDetailEvent, InvoiceDetailState> {
  final GetInvoiceDetailUseCase _getInvoiceDetailUseCase;
  final DownloadInvoicePdfUseCase _downloadInvoicePdfUseCase;

  InvoiceDetailBloc(
      this._getInvoiceDetailUseCase,
      this._downloadInvoicePdfUseCase,
      ) : super(const InvoiceDetailInitialState()) {
    on<FetchInvoiceDetailEvent>(_onFetch);
    on<DownloadInvoicePdfEvent>(_onDownloadPdf);
  }

  Future<void> _onFetch(
      FetchInvoiceDetailEvent event,
      Emitter<InvoiceDetailState> emit,
      ) async {
    emit(const InvoiceDetailLoadingState());

    final result = await _getInvoiceDetailUseCase(id: event.invoiceId);

    result.fold(
      onFailure: (failure) => emit(InvoiceDetailErrorState(failure.message)),
      onSuccess: (response) {
        if (response.data != null) {
          emit(InvoiceDetailLoadedState(response.data!));
        } else {
          emit(const InvoiceDetailErrorState('Failed to load invoice details.'));
        }
      },
    );
  }

  Future<void> _onDownloadPdf(
      DownloadInvoicePdfEvent event,
      Emitter<InvoiceDetailState> emit,
      ) async {
    final currentState = state;
    emit(const InvoicePdfDownloadingState());

    final result = await _downloadInvoicePdfUseCase(id: event.invoiceId);

    result.fold(
      onFailure: (failure) {
        emit(InvoiceDetailErrorState(failure.message));
      },
      onSuccess: (bytes) {
        emit(InvoicePdfDownloadedState(
          pdfBytes: bytes,
          fileName: 'Invoice_${event.invoiceId}.pdf',
        ));
        // Restore loaded state if previous state had data
        if (currentState is InvoiceDetailLoadedState) {
          emit(currentState);
        }
      },
    );
  }
}