import '../../../../core/error/result.dart';
import '../../../model/customer_model/service_status_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetServiceStatusUseCase {
  final CustomerRepo _repository;
  GetServiceStatusUseCase(this._repository);

  Future<Result<ServiceStatusResModel>> call() =>
      _repository.getServiceStatus();
}