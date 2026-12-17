import '../../../core/error/result.dart';
import '../../model/customer_model/quote_model.dart';

abstract class QuotesRepo {
  Future<Result<QuotesResModel>> getQuotes();

  Future<Result<ApproveQuoteResModel>> approveQuote({
    required String quoteId,
    String? idempotencyKey,
  });

  Future<Result<DeclineQuoteResModel>> declineQuote({
    required String quoteId,
    String? reason,
    String? idempotencyKey,
  });
}