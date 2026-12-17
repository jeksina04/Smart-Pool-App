import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_company_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetCustomerCompaniesUseCase {
  final CustomerRepo _repository;
  GetCustomerCompaniesUseCase(this._repository);

  Future<Result<CustomerCompanyResModel>> call() => _repository.getCustomerCompanies();
}