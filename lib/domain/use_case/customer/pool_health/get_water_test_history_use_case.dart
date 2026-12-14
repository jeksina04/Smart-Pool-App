import '../../../../core/error/result.dart';
import '../../../model/customer_model/water_test_history_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetWaterTestHistoryUseCase {
  final CustomerRepo _repository;
  GetWaterTestHistoryUseCase(this._repository);

  Future<Result<WaterTestHistoryResModel>> call({int weeks = 8}) =>
      _repository.getWaterTestHistory(weeks: weeks);
}