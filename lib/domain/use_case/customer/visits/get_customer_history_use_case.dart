import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_history_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetCustomerHistoryUseCase {
  final CustomerRepo _repository;
  GetCustomerHistoryUseCase(this._repository);

  Future<Result<CustomerHistoryResModel>> call({String? kind, int limit = 20}) =>
      _repository.getCustomerHistory(kind: kind, limit: limit);
}