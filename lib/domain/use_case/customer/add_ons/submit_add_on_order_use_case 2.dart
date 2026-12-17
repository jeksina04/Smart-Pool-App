import '../../../../core/error/result.dart';
import '../../../model/customer_model/add_on_checkout_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class SubmitAddOnOrderUseCase {
  final CustomerRepo _repository;

  SubmitAddOnOrderUseCase(this._repository);

  Future<Result<AddOnOrderResModel>> call({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  }) {
    return _repository.createAddOnOrder(
      addOnId: addOnId,
      paymentMethodId: paymentMethodId,
      acceptedFeeInCents: acceptedFeeInCents,
      photoKeys: photoKeys,
      notes: notes,
      preferredDate: preferredDate,
      idempotencyKey: idempotencyKey,
    );
  }
}