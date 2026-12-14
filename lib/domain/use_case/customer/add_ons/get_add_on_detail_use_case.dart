import '../../../../core/error/result.dart';
import '../../../model/customer_model/add_ons_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetAddOnDetailUseCase {
  final CustomerRepo _repository;
  GetAddOnDetailUseCase(this._repository);

  Future<Result<AddOnDetailResModel>> call({required String id}) =>
      _repository.getAddOnDetail(id: id);
}