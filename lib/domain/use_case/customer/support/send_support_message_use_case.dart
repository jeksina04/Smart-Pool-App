import '../../../../core/error/result.dart';
import '../../../model/customer_model/support_chat_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class SendSupportMessageUseCase {
  final CustomerRepo _repository;
  SendSupportMessageUseCase(this._repository);

  Future<Result<SendMessageResModel>> call({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  }) =>
      _repository.sendSupportMessage(
        body: body,
        clientUuid: clientUuid,
        attachmentStorageKey: attachmentStorageKey,
        idempotencyKey: idempotencyKey,
      );
}