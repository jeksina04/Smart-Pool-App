import '../../../../core/error/result.dart';
import '../../../model/customer_model/pool_health_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetPoolHealthUseCase {
  final CustomerRepo _repository;
  GetPoolHealthUseCase(this._repository);

  Future<Result<PoolHealthResModel>> call() => _repository.getPoolHealth();
}