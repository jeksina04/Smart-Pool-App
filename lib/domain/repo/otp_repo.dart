import '../model/otp_model.dart';
import '../model/reset_password_model.dart';
import 'otp_data_source.dart';

class OtpRepo {
  final OtpDataSource otpDataSource;

  OtpRepo(this.otpDataSource);

  Future<SendOtpResModel> sendOtp({
    required String phone,
    required String email,
    required OtpPurpose purpose,
    String countryCode = "US",
    String? idempotencyKey,
  }) {
    return otpDataSource.sendOtp(
      phone: phone,
      email: email,
      purpose: purpose,
      countryCode: countryCode,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<VerifyOtpResModel> verifyOtp({
    required String phone,
    required String code,
    required OtpPurpose purpose,
    String countryCode = "US",
    String? idempotencyKey,
  }) {
    return otpDataSource.verifyOtp(
      phone: phone,
      code: code,
      purpose: purpose,
      countryCode: countryCode,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<ResetPasswordResModel> resetPassword(
    ResetPasswordReqModel request, {
    String? idempotencyKey,
  }) {
    return otpDataSource.resetPassword(
      request,
      idempotencyKey: idempotencyKey,
    );
  }
}
