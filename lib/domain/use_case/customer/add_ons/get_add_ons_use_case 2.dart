import '../../../../core/error/result.dart';
import '../../../model/customer_model/add_ons_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetAddOnsUseCase {
  final CustomerRepo _repository;
  GetAddOnsUseCase(this._repository);

  Future<Result<AddOnsResModel>> call() => _repository.getAddOns();
}