import '../../../../core/error/result.dart';
import '../../../model/customer_model/technician_profile_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetTechnicianProfileUseCase {
  final CustomerRepo _repository;
  GetTechnicianProfileUseCase(this._repository);

  Future<Result<TechnicianProfileResModel>> call({required String id}) =>
      _repository.getTechnicianProfile(id: id);
}