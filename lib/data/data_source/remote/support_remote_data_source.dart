import 'package:dio/dio.dart';
import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import '../../../domain/model/customer_model/help_and_support_model.dart';
import '../../../domain/model/customer_model/service_request_model.dart';
import '../../../domain/model/customer_model/support_chat_model.dart';
import '../../../domain/model/customer_model/support_report_model.dart';

abstract class SupportRemoteDataSource {
  Future<SupportMessagesResModel> getSupportMessages({int limit = 50, String? before});
  Future<SupportSocketAuthResModel> getSupportSocketAuth();
  Future<UploadUrlResModel> getChatPhotoUploadUrl({required String clientUuid});
  Future<SendMessageResModel> sendSupportMessage({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  });
  Future<MarkSupportReadResModel> markSupportRead();
  Future<SupportReportOptionsResModel> getSupportReportOptions();
  Future<CreateSupportReportResModel> createSupportReport({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  });
  Future<HelpAndSupportResModel> getHelpAndSupport();
}

class SupportRemoteDataSourceImpl with ApiCaller implements SupportRemoteDataSource {
  @override
  Future<SupportMessagesResModel> getSupportMessages({int limit = 50, String? before}) async {
    final queryParams = {'limit': limit, if (before != null && before.isNotEmpty) 'before': before};
    var data = await execute(apiCaller.get(url: api_constants.customerSupportMessages, queryParams: queryParams));
    return SupportMessagesResModel.fromJson(data);
  }

  @override
  Future<SupportSocketAuthResModel> getSupportSocketAuth() async {
    var data = await execute(apiCaller.get(url: api_constants.customerSupportSocketAuth));
    return SupportSocketAuthResModel.fromJson(data);
  }

  @override
  Future<UploadUrlResModel> getChatPhotoUploadUrl({required String clientUuid}) async {
    final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: '/api/mob/customer/uploads',
        data: {
          'purpose': 'chat_photo',
          'mimeType': 'image/jpeg',
          'clientUuid': clientUuid,
        },
        options: options,
      ),
    );
    return UploadUrlResModel.fromJson(data);
  }

  @override
  Future<SendMessageResModel> sendSupportMessage({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    final payload = {
      'body': body,
      'clientUuid': clientUuid,
      if (attachmentStorageKey != null && attachmentStorageKey.isNotEmpty)
        'attachmentStorageKey': attachmentStorageKey,
    };

    var data = await execute(
      apiCaller.post(url: api_constants.customerSupportMessages, data: payload, options: options),
    );
    return SendMessageResModel.fromJson(data);
  }

  @override
  Future<MarkSupportReadResModel> markSupportRead() async {
    final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(url: api_constants.customerSupportRead, data: {}, options: options),
    );
    return MarkSupportReadResModel.fromJson(data);
  }

  @override
  Future<SupportReportOptionsResModel> getSupportReportOptions() async {
    var data = await execute(apiCaller.get(url: api_constants.customerSupportReports));
    return SupportReportOptionsResModel.fromJson(data);
  }

  @override
  Future<CreateSupportReportResModel> createSupportReport({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(url: api_constants.customerSupportReports, data: body, options: options),
    );
    return CreateSupportReportResModel.fromJson(data);
  }


  @override
  Future<HelpAndSupportResModel> getHelpAndSupport() async {
    final data = await execute(apiCaller.get(url: api_constants.customerHelp,),);
    return HelpAndSupportResModel.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

}