import '../model/logout_model.dart';
import '../repo/login_repo.dart';

class Logout {
  final LoginRepo _loginRepo;

  Logout(this._loginRepo);

  Future<LogoutResModel> call({
    required String refreshToken,
    String? idempotencyKey,
  }) =>
      _loginRepo.logout(
        refreshToken: refreshToken,
        idempotencyKey: idempotencyKey,
      );

  Future<LogoutResModel> invoke({
    required String refreshToken,
    String? idempotencyKey,
  }) =>
      call(refreshToken: refreshToken, idempotencyKey: idempotencyKey);
}
