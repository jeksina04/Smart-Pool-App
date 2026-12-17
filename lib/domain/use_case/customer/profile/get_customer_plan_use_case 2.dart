import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_plan_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetCustomerPlanUseCase {
  final CustomerRepo _repository;
  GetCustomerPlanUseCase(this._repository);

  Future<Result<CustomerPlanResModel>> call() =>
      _repository.getCustomerPlan();
}