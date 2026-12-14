import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_licence_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetCustomerLicenceUseCase {
  final CustomerRepo _repository;
  GetCustomerLicenceUseCase(this._repository);

  Future<Result<CustomerLicenceResModel>> call() =>
      _repository.getCustomerLicence();
}