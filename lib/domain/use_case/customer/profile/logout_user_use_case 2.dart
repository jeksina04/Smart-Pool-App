import '../../../../core/error/result.dart';
import '../../../model/customer_model/logout_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class LogoutUserUseCase {
  final CustomerRepo _repository;
  LogoutUserUseCase(this._repository);

  Future<Result<LogoutResModel>> call({
    required String refreshToken,
    String? idempotencyKey,
  }) =>
      _repository.logoutUser(
        refreshToken: refreshToken,
        idempotencyKey: idempotencyKey,
      );
}