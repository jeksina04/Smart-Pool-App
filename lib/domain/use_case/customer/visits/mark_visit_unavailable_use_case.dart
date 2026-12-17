import '../../../../core/error/result.dart';
import '../../../model/customer_model/scheduled_visits_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class MarkVisitUnavailableUseCase {
  final CustomerRepo _repository;
  MarkVisitUnavailableUseCase(this._repository);

  Future<Result<VisitUnavailableResModel>> call({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  }) =>
      _repository.markVisitUnavailable(
        visitId: visitId,
        reason: reason,
        note: note,
        idempotencyKey: idempotencyKey,
      );
}