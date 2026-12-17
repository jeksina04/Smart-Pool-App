import '../../../../core/error/result.dart';
import '../../../model/customer_model/service_request_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class CreateServiceRequestUseCase {
  final CustomerRepo _repository;
  CreateServiceRequestUseCase(this._repository);

  Future<Result<ServiceRequestResModel>> call({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) =>
      _repository.createServiceRequest(
        body: body,
        idempotencyKey: idempotencyKey,
      );
}