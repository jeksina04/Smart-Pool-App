import '../../../../core/error/result.dart';
import '../../../model/customer_model/support_chat_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetSupportMessagesUseCase {
  final CustomerRepo _repository;
  GetSupportMessagesUseCase(this._repository);

  Future<Result<SupportMessagesResModel>> call({int limit = 50, String? before}) =>
      _repository.getSupportMessages(limit: limit, before: before);
}