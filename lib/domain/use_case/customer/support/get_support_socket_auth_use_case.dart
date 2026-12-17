import '../../../../core/error/result.dart';
import '../../../model/customer_model/support_chat_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetSupportSocketAuthUseCase {
  final CustomerRepo _repository;
  GetSupportSocketAuthUseCase(this._repository);

  Future<Result<SupportSocketAuthResModel>> call() =>
      _repository.getSupportSocketAuth();
}