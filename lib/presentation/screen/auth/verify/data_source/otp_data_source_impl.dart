import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/domain/model/otp_model.dart';
import 'package:flutter_skeleton/domain/model/reset_password_model.dart';
import 'package:flutter_skeleton/domain/repo/otp_data_source.dart';

class OtpDataSourceImpl extends OtpDataSource with ApiCaller {
  String _cleanPhone(String raw, {String countryCode = 'US'}) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final code = countryCode.trim().toUpperCase();
    if ((code == 'US' || code == 'CA' || code.isEmpty) &&
        digits.length == 11 &&
        digits.startsWith('1')) {
      return digits.substring(1);
    }
    return digits.isNotEmpty ? digits : raw;
  }

  String _formatPhoneForPurpose(
    String raw,
    OtpPurpose purpose, {
    String countryCode = 'US',
  }) {
    if (purpose == OtpPurpose.change_phone) {
      final trimmed = raw.trim();
      final digits = trimmed.replaceAll(RegExp(r'\D'), '');
      if (digits.isEmpty) return trimmed;
      return trimmed.startsWith('+') ? '+$digits' : '+$digits';
    }
    return _cleanPhone(raw, countryCode: countryCode);
  }

  Map<String, dynamic>? _idempotencyHeaders(String? idempotencyKey) {
    if (idempotencyKey == null || idempotencyKey.trim().isEmpty) return null;
    return {'Idempotency-Key': idempotencyKey.trim()};
  }

  @override
  Future<SendOtpResModel> sendOtp({
    required String phone,
    required String email,
    required OtpPurpose purpose,
    String countryCode = "US",
    String? idempotencyKey,
  }) async {
    final Map<String, dynamic> body = {
      "purpose": purpose.value,
    };
    if (phone.trim().isNotEmpty) {
      body["phone"] = _formatPhoneForPurpose(phone, purpose, countryCode: countryCode);
      body["countryCode"] = countryCode;
    }
    if (email.trim().isNotEmpty) {
      body["email"] = email.trim();
    }

    var data = await execute(
      apiCaller.post(
        url: api_constants.sendOtp,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return SendOtpResModel.fromJson(data);
  }

  @override
  Future<VerifyOtpResModel> verifyOtp({
    required String phone,
    required String code,
    required OtpPurpose purpose,
    String countryCode = "US",
    String? idempotencyKey,
  }) async {
    final Map<String, dynamic> body = {
      "purpose": purpose.value,
      "code": code,
    };
    if (phone.trim().isNotEmpty) {
      body["phone"] = _formatPhoneForPurpose(phone, purpose, countryCode: countryCode);
      body["countryCode"] = countryCode;
    }

    var data = await execute(
      apiCaller.post(
        url: api_constants.verifyOtp,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
      redirectOnUnauthorized: purpose != OtpPurpose.change_phone,
    );
    return VerifyOtpResModel.fromJson(data);
  }

  @override
  Future<ResetPasswordResModel> resetPassword(
    ResetPasswordReqModel request, {
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: api_constants.resetPassword,
        data: request.toJson(),
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return ResetPasswordResModel.fromJson(data);
  }
}
