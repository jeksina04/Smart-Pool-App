import '../../../../core/error/result.dart';
import '../../../model/customer_model/service_request_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetPhotoUploadUrlUseCase {
  final CustomerRepo _repository;
  GetPhotoUploadUrlUseCase(this._repository);

  Future<Result<UploadUrlResModel>> call({required String clientUuid}) =>
      _repository.getPhotoUploadUrl(clientUuid: clientUuid);
}