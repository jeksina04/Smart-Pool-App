import '../../../../core/error/result.dart';
import '../../../model/customer_model/scheduled_visits_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetScheduledVisitsUseCase {
  final CustomerRepo _repository;
  GetScheduledVisitsUseCase(this._repository);

  Future<Result<ScheduledVisitsResModel>> call() => _repository.getScheduledVisits();
}