import 'package:dio/dio.dart';
import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import '../../../domain/model/customer_model/quote_model.dart';

abstract class QuotesRemoteDataSource {
  Future<QuotesResModel> getQuotes();
  Future<ApproveQuoteResModel> approveQuote({required String quoteId, String? idempotencyKey});
  Future<DeclineQuoteResModel> declineQuote({required String quoteId, String? reason, String? idempotencyKey});
}

class QuotesRemoteDataSourceImpl with ApiCaller implements QuotesRemoteDataSource {
  @override
  Future<QuotesResModel> getQuotes() async {
    var data = await execute(apiCaller.get(url: api_constants.customerQuotes));
    return QuotesResModel.fromJson(data);
  }

  @override
  Future<ApproveQuoteResModel> approveQuote({required String quoteId, String? idempotencyKey}) async {
    final options = idempotencyKey != null && idempotencyKey.isNotEmpty
        ? Options(headers: {'Idempotency-Key': idempotencyKey})
        : null;
    var data = await execute(
      apiCaller.post(url: '${api_constants.customerQuotes}/$quoteId/approve', data: {}, options: options),
    );
    return ApproveQuoteResModel.fromJson(data);
  }

  @override
  Future<DeclineQuoteResModel> declineQuote({
    required String quoteId,
    String? reason,
    String? idempotencyKey,
  }) async {
    final body = {if (reason != null && reason.isNotEmpty) 'reason': reason};
    final options = idempotencyKey != null && idempotencyKey.isNotEmpty
        ? Options(headers: {'Idempotency-Key': idempotencyKey})
        : null;
    var data = await execute(
      apiCaller.post(url: '${api_constants.customerQuotes}/$quoteId/decline', data: body, options: options),
    );
    return DeclineQuoteResModel.fromJson(data);
  }
}