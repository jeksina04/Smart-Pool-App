import 'package:flutter_skeleton/domain/model/login_model.dart';
import 'package:flutter_skeleton/domain/model/logout_model.dart';

abstract class LoginDataSource {
  Future<LoginResModel> login({
    required UserRole role,
    required String email,
    required String password,
  });

  Future<LogoutResModel> logout({
    required String refreshToken,
    String? idempotencyKey,
  });
}
