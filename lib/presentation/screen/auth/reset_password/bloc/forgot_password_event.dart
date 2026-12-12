abstract class ForgotPasswordEvent {}

class SendOtpEvent extends ForgotPasswordEvent {
  final String phone;
  final String countryCode;

  SendOtpEvent(this.phone, {this.countryCode = 'US'});
}

class VerifyOtpEvent extends ForgotPasswordEvent {
  final String phone;
  final String code;
  final String countryCode;

  VerifyOtpEvent(this.phone, this.code, {this.countryCode = 'US'});
}

class SubmitResetPasswordEvent extends ForgotPasswordEvent {
  final String token;
  final String phone;
  final String newPassword;
  final String confirmPassword;

  SubmitResetPasswordEvent({
    required this.token,
    required this.phone,
    required this.newPassword,
    required this.confirmPassword,
  });
}