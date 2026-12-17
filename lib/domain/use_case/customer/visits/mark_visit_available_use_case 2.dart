import '../../../../core/error/result.dart';
import '../../../model/customer_model/scheduled_visits_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class MarkVisitAvailableUseCase {
  final CustomerRepo _repository;
  MarkVisitAvailableUseCase(this._repository);

  Future<Result<VisitAvailableResModel>> call({
    required String visitId,
    String? idempotencyKey,
  }) =>
      _repository.markVisitAvailable(
        visitId: visitId,
        idempotencyKey: idempotencyKey,
      );
}