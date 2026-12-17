import 'package:dio/dio.dart';
import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/domain/model/customer_model/invoice_detail_model.dart';
import 'package:flutter_skeleton/domain/model/customer_model/pay_invoice_model.dart';

abstract class PayInvoiceRemoteDataSource {
  Future<InvoiceDetailResModel> getInvoiceDetail({required String id});

  Future<List<int>> downloadInvoicePdf({required String id});

  Future<InvoiceFeeQuoteResModel> getInvoiceFeeQuote({
    required String invoiceId,
    required String paymentMethodId,
    required String idempotencyKey,
  });

  Future<PayInvoiceResModel> payInvoice({
    required String invoiceId,
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  });

  Future<PayAllQuoteResModel> getPayAllQuote({
    required String paymentMethodId,
    required String idempotencyKey,
  });

  Future<PayAllResModel> payAllInvoices({
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  });
}

class PayInvoiceRemoteDataSourceImpl
    with ApiCaller
    implements PayInvoiceRemoteDataSource {
  Map<String, dynamic> _parseResponse(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response;
    }
    throw const FormatException('Invalid pay invoice response format.');
  }

  @override
  Future<InvoiceDetailResModel> getInvoiceDetail({required String id}) async {
    var data = await execute(apiCaller.get(url: '${api_constants.customerInvoices}/$id'));
    return InvoiceDetailResModel.fromJson(_parseResponse(data));
  }

  @override
  Future<List<int>> downloadInvoicePdf({required String id}) async {
    var data = await execute(
      apiCaller.get(
        url: '${api_constants.customerInvoices}/$id/pdf',
        options: Options(responseType: ResponseType.bytes),
      ),
    );
    return List<int>.from(data);
  }

  @override
  Future<InvoiceFeeQuoteResModel> getInvoiceFeeQuote({
    required String invoiceId,
    required String paymentMethodId,
    required String idempotencyKey,
  }) async {
    final response = await execute(
      apiCaller.post(
        url: '${api_constants.customerInvoices}/$invoiceId/fee-quote',
        data: {'paymentMethodId': paymentMethodId},
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      ),
    );
    return InvoiceFeeQuoteResModel.fromJson(_parseResponse(response));
  }

  @override
  Future<PayInvoiceResModel> payInvoice({
    required String invoiceId,
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  }) async {
    final response = await execute(
      apiCaller.post(
        url: '${api_constants.customerInvoices}/$invoiceId/pay',
        data: {
          'paymentMethodId': paymentMethodId,
          'acceptedFeeInCents': acceptedFeeInCents,
        },
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      ),
    );
    return PayInvoiceResModel.fromJson(_parseResponse(response));
  }

  @override
  Future<PayAllQuoteResModel> getPayAllQuote({
    required String paymentMethodId,
    required String idempotencyKey,
  }) async {
    final response = await execute(
      apiCaller.post(
        url: '${api_constants.customerInvoices}/pay-all/quote',
        data: {'paymentMethodId': paymentMethodId},
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      ),
    );
    return PayAllQuoteResModel.fromJson(_parseResponse(response));
  }

  @override
  Future<PayAllResModel> payAllInvoices({
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  }) async {
    final response = await execute(
      apiCaller.post(
        url: '${api_constants.customerInvoices}/pay-all',
        data: {
          'paymentMethodId': paymentMethodId,
          'acceptedFeeInCents': acceptedFeeInCents,
        },
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      ),
    );
    return PayAllResModel.fromJson(_parseResponse(response));
  }
}