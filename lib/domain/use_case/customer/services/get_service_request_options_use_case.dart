import '../../../../core/error/result.dart';
import '../../../model/customer_model/service_request_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetServiceRequestOptionsUseCase {
  final CustomerRepo _repository;
  GetServiceRequestOptionsUseCase(this._repository);

  Future<Result<ServiceRequestOptionsResModel>> call() =>
      _repository.getServiceRequestOptions();
}