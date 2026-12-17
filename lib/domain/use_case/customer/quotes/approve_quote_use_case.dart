import '../../../../core/error/result.dart';
import '../../../model/customer_model/quote_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class ApproveQuoteUseCase {
  final CustomerRepo _repository;

  ApproveQuoteUseCase(this._repository);

  Future<Result<ApproveQuoteResModel>> call({
    required String quoteId,
    String? idempotencyKey,
  }) {
    return _repository.approveQuote(
      quoteId: quoteId,
      idempotencyKey: idempotencyKey,
    );
  }
}