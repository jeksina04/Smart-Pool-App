import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../domain/model/customer_model/help_and_support_model.dart';
import '../../../domain/model/customer_model/support_chat_model.dart';
import '../../../domain/model/customer_model/support_report_model.dart';
import '../../../domain/repo/customer_repo/support_repo.dart';
import '../../domain/model/customer_model/service_request_model.dart';
import '../data_source/remote/support_remote_data_source.dart';

class SupportRepositoryImpl implements SupportRepo {
  final SupportRemoteDataSource remoteDataSource;

  SupportRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<SupportMessagesResModel>> getSupportMessages({int limit = 50, String? before}) =>
      _safeCall(() => remoteDataSource.getSupportMessages(limit: limit, before: before));

  @override
  Future<Result<SupportSocketAuthResModel>> getSupportSocketAuth() => _safeCall(remoteDataSource.getSupportSocketAuth);

  @override
  Future<Result<UploadUrlResModel>> getChatPhotoUploadUrl({required String clientUuid}) =>
      _safeCall(() => remoteDataSource.getChatPhotoUploadUrl(clientUuid: clientUuid));

  @override
  Future<Result<SendMessageResModel>> sendSupportMessage({required String body, required String clientUuid, String? attachmentStorageKey, String? idempotencyKey}) =>
      _safeCall(() => remoteDataSource.sendSupportMessage(body: body, clientUuid: clientUuid, attachmentStorageKey: attachmentStorageKey, idempotencyKey: idempotencyKey));

  @override
  Future<Result<MarkSupportReadResModel>> markSupportRead() => _safeCall(remoteDataSource.markSupportRead);

  @override
  Future<Result<SupportReportOptionsResModel>> getSupportReportOptions() => _safeCall(remoteDataSource.getSupportReportOptions);

  @override
  Future<Result<CreateSupportReportResModel>> createSupportReport({required Map<String, dynamic> body, String? idempotencyKey}) =>
      _safeCall(() => remoteDataSource.createSupportReport(body: body, idempotencyKey: idempotencyKey));

  @override
  Future<Result<HelpAndSupportResModel>> getHelpAndSupport() => _safeCall(remoteDataSource.getHelpAndSupport);

  Future<Result<T>> _safeCall<T>(Future<T> Function() call) async {
    try {
      final res = await call();
      return Success(res);
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  Failure _mapDioException(DioException e) => ServerFailure(e.message ?? 'Server error');
}