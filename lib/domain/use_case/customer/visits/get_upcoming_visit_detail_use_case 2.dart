import '../../../../core/error/result.dart';
import '../../../model/customer_model/upcoming_visit_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetUpcomingVisitDetailUseCase {
  final CustomerRepo _repository;
  GetUpcomingVisitDetailUseCase(this._repository);

  Future<Result<UpcomingVisitResModel>> call({required String visitId}) =>
      _repository.getUpcomingVisitDetail(visitId: visitId);
}