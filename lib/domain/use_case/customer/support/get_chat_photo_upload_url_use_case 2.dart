import '../../../../core/error/result.dart';
import '../../../model/customer_model/service_request_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetChatPhotoUploadUrlUseCase {
  final CustomerRepo _repository;
  GetChatPhotoUploadUrlUseCase(this._repository);

  Future<Result<UploadUrlResModel>> call({required String clientUuid}) =>
      _repository.getChatPhotoUploadUrl(clientUuid: clientUuid);
}