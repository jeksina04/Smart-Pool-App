import '../../../../core/error/result.dart';
import '../../../model/customer_model/upcoming_visit_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class UpdateVisitNoteUseCase {
  final CustomerRepo _repository;
  UpdateVisitNoteUseCase(this._repository);

  Future<Result<UpcomingVisitResModel>> call({
    required String visitId,
    required String note,
    String? idempotencyKey,
  }) =>
      _repository.updateVisitNote(
        visitId: visitId,
        note: note,
        idempotencyKey: idempotencyKey,
      );
}