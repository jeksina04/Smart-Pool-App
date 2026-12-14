import '../../../../core/error/result.dart';
import '../../../model/customer_model/rate_visit_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class RateVisitUseCase {
  final CustomerRepo _repository;
  RateVisitUseCase(this._repository);

  Future<Result<RateVisitResModel>> call({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  }) =>
      _repository.rateVisit(
        visitId: visitId,
        rating: rating,
        feedback: feedback,
        idempotencyKey: idempotencyKey,
      );
}