import '../../../../core/error/result.dart';
import '../../../model/customer_model/add_on_checkout_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class CancelAddOnOrderUseCase {
  final CustomerRepo _repository;
  CancelAddOnOrderUseCase(this._repository);

  Future<Result<CancelAddOnOrderResModel>> call({
    required String workOrderId,
    String? idempotencyKey,
  }) =>
      _repository.cancelAddOnOrder(
        workOrderId: workOrderId,
        idempotencyKey: idempotencyKey,
      );
}