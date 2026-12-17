import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_plan_model.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class RequestPlanChangeUseCase {
  final CustomerBillingRepo _repository;
  RequestPlanChangeUseCase(this._repository);

  Future<Result<PlanChangeRequestResModel>> call({
    String? desiredPlanId,
    String? desiredFrequency,
    String? notes,
    required String idempotencyKey,
  }) =>
      _repository.requestPlanChange(
        desiredPlanId: desiredPlanId,
        desiredFrequency: desiredFrequency,
        notes: notes,
        idempotencyKey: idempotencyKey,
      );
}