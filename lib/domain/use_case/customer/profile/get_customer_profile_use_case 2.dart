import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_profile_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetCustomerProfileUseCase {
  final CustomerRepo _repository;
  GetCustomerProfileUseCase(this._repository);

  Future<Result<CustomerProfileResModel>> call() => _repository.getCustomerProfile();
}