import 'package:dio/dio.dart';

import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/domain/model/customer_model/customer_profile_model.dart';
import 'package:flutter_skeleton/domain/model/customer_model/service_request_model.dart';
import 'package:flutter_skeleton/domain/model/customer_model/settings_model.dart';

abstract class SettingsRemoteDataSource {
  Future<CustomerProfileResModel> getProfile();

  Future<CustomerProfileResModel> updateProfileName({
    required String firstName,
    required String lastName,
    required String idempotencyKey,
  });

  Future<NotificationPreferencesResModel> getNotificationPreferences();

  Future<NotificationPreferencesResModel> updateNotificationPreferences({
    required Map<String, dynamic> changes,
    required String idempotencyKey,
  });

  Future<ReportEmailsResModel> getReportEmails();

  Future<ReportEmailsResModel> updateReportEmails({
    required bool sendReports,
    required List<String> extraEmails,
    required String idempotencyKey,
  });

  Future<UploadUrlResModel> getAvatarUploadUrl({
    required String clientUuid,
    required String idempotencyKey,
  });

  Future<void> uploadAvatarBytes({
    required String uploadUrl,
    required List<int> bytes,
  });

  Future<SaveAvatarResModel> saveAvatarPhoto({
    required String storageKey,
    required String idempotencyKey,
  });

  Future<Map<String, dynamic>> savePhone({
    required String phone,
    required String countryCode,
    required String verificationToken,
    required String idempotencyKey,
  });

  Future<Map<String, dynamic>> saveEmail({
    required String email,
    required String verificationToken,
    required String idempotencyKey,
  });
}

class SettingsRemoteDataSourceImpl
    with ApiCaller
    implements SettingsRemoteDataSource {

  @override
  Future<CustomerProfileResModel> getProfile() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerProfile),
    );
    return CustomerProfileResModel.fromJson(data);
  }

  @override
  Future<CustomerProfileResModel> updateProfileName({
    required String firstName,
    required String lastName,
    required String idempotencyKey,
  }) async {
    final options = Options(headers: {'Idempotency-Key': idempotencyKey});
    var data = await execute(
      apiCaller.patch(
        url: api_constants.customerProfile,
        data: {'firstName': firstName, 'lastName': lastName},
        options: options,
      ),
    );
    return CustomerProfileResModel.fromJson(data);
  }

  @override
  Future<NotificationPreferencesResModel> getNotificationPreferences() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerNotificationPreferences),
    );
    return NotificationPreferencesResModel.fromJson(data);
  }

  @override
  Future<NotificationPreferencesResModel> updateNotificationPreferences({
    required Map<String, dynamic> changes,
    required String idempotencyKey,
  }) async {
    final options = Options(headers: {'Idempotency-Key': idempotencyKey});
    var data = await execute(
      apiCaller.patch(
        url: api_constants.customerNotificationPreferences,
        data: changes,
        options: options,
      ),
    );
    return NotificationPreferencesResModel.fromJson(data);
  }

  @override
  Future<ReportEmailsResModel> getReportEmails() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerReportEmails),
    );
    return ReportEmailsResModel.fromJson(data);
  }

  @override
  Future<ReportEmailsResModel> updateReportEmails({
    required bool sendReports,
    required List<String> extraEmails,
    required String idempotencyKey,
  }) async {
    final options = Options(headers: {'Idempotency-Key': idempotencyKey});
    var data = await execute(
      apiCaller.put(
        url: api_constants.customerReportEmails,
        data: {
          'sendReports': sendReports,
          'extraEmails': extraEmails,
        },
        options: options,
      ),
    );
    return ReportEmailsResModel.fromJson(data);
  }

  @override
  Future<UploadUrlResModel> getAvatarUploadUrl({
    required String clientUuid,
    required String idempotencyKey,
  }) async {
    final options = Options(headers: {'Idempotency-Key': idempotencyKey});
    var data = await execute(
      apiCaller.post(
        url: api_constants.customerUploads,
        data: {
          'purpose': 'avatar',
          'mimeType': 'image/jpeg',
          'clientUuid': clientUuid,
        },
        options: options,
      ),
    );
    return UploadUrlResModel.fromJson(data);
  }

  @override
  Future<void> uploadAvatarBytes({
    required String uploadUrl,
    required List<int> bytes,
  }) async {
    final dio = Dio();
    await dio.put(
      uploadUrl,
      data: Stream.fromIterable(bytes.map((e) => [e])),
      options: Options(
        headers: {
          Headers.contentLengthHeader: bytes.length,
          'Content-Type': 'image/jpeg',
        },
      ),
    );
  }

  @override
  Future<SaveAvatarResModel> saveAvatarPhoto({
    required String storageKey,
    required String idempotencyKey,
  }) async {
    final options = Options(headers: {'Idempotency-Key': idempotencyKey});
    var data = await execute(
      apiCaller.post(
        url: api_constants.customerProfilePhoto,
        data: {'storageKey': storageKey},
        options: options,
      ),
    );
    return SaveAvatarResModel.fromJson(data);
  }

  @override
  Future<Map<String, dynamic>> savePhone({
    required String phone,
    required String countryCode,
    required String verificationToken,
    required String idempotencyKey,
  }) async {
    final options = Options(headers: {'Idempotency-Key': idempotencyKey});
    var data = await execute(
      apiCaller.post(
        url: api_constants.customerProfilePhone,
        data: {
          'phone': phone,
          'countryCode': countryCode,
          'verificationToken': verificationToken,
        },
        options: options,
      ),
    );
    return Map<String, dynamic>.from(data as Map);
  }

  @override
  Future<Map<String, dynamic>> saveEmail({
    required String email,
    required String verificationToken,
    required String idempotencyKey,
  }) async {
    final options = Options(headers: {'Idempotency-Key': idempotencyKey});
    var data = await execute(
      apiCaller.post(
        url: api_constants.customerProfileEmail,
        data: {
          'email': email,
          'verificationToken': verificationToken,
        },
        options: options,
      ),
    );
    return Map<String, dynamic>.from(data as Map);
  }
}