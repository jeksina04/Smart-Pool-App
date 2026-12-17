import '../../../core/error/result.dart';
import '../../model/customer_model/help_and_support_model.dart';
import '../../model/customer_model/service_request_model.dart';
import '../../model/customer_model/support_chat_model.dart';
import '../../model/customer_model/support_report_model.dart';

abstract class SupportRepo {
  Future<Result<SupportMessagesResModel>> getSupportMessages({
    int limit = 50,
    String? before,
  });

  Future<Result<SupportSocketAuthResModel>> getSupportSocketAuth();

  Future<Result<UploadUrlResModel>> getChatPhotoUploadUrl({
    required String clientUuid,
  });

  Future<Result<SendMessageResModel>> sendSupportMessage({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  });

  Future<Result<MarkSupportReadResModel>> markSupportRead();

  Future<Result<SupportReportOptionsResModel>> getSupportReportOptions();

  Future<Result<CreateSupportReportResModel>> createSupportReport({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  });

  Future<Result<HelpAndSupportResModel>> getHelpAndSupport();
}