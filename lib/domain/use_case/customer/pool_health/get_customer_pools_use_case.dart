import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_pools_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetCustomerPoolsUseCase {
  final CustomerRepo _repository;
  GetCustomerPoolsUseCase(this._repository);

  Future<Result<CustomerPoolsResModel>> call() =>
      _repository.getCustomerPools();
}