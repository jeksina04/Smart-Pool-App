import '../../../../core/error/result.dart';
import '../../../model/customer_model/support_chat_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class MarkSupportReadUseCase {
  final CustomerRepo _repository;
  MarkSupportReadUseCase(this._repository);

  Future<Result<MarkSupportReadResModel>> call() =>
      _repository.markSupportRead();
}