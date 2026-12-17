import '../../../../core/error/result.dart';
import '../../../model/customer_model/visit_detail_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetVisitDetailUseCase {
  final CustomerRepo _repository;
  GetVisitDetailUseCase(this._repository);

  Future<Result<VisitDetailResModel>> call({required String visitId}) =>
      _repository.getVisitDetail(visitId: visitId);
}