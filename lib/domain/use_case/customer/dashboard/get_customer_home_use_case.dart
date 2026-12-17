import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_home_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetCustomerHomeUseCase {
  final CustomerRepo _repository;

  GetCustomerHomeUseCase(this._repository);

  Future<Result<CustomerHomeResModel>> call() {
    return _repository.getCustomerHome();
  }
}