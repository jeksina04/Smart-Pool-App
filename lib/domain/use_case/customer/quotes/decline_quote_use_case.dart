import '../../../../core/error/result.dart';
import '../../../model/customer_model/quote_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class DeclineQuoteUseCase {
  final CustomerRepo _repository;
  DeclineQuoteUseCase(this._repository);

  Future<Result<DeclineQuoteResModel>> call({required String quoteId, String? reason}) =>
      _repository.declineQuote(quoteId: quoteId, reason: reason);
}