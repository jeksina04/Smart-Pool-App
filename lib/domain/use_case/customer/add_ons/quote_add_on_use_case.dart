import '../../../../core/error/result.dart';
import '../../../model/customer_model/add_on_checkout_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class QuoteAddOnUseCase {
  final CustomerRepo _repository;

  QuoteAddOnUseCase(this._repository);

  Future<Result<AddOnQuoteResModel>> call({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  }) {
    return _repository.quoteAddOn(
      addOnId: addOnId,
      paymentMethodId: paymentMethodId,
      idempotencyKey: idempotencyKey,
    );
  }
}