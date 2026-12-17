import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../domain/model/customer_model/service_request_model.dart';
import '../../../domain/repo/customer_repo/service_requests_repo.dart';
import '../data_source/remote/visits_remote_data_source.dart';
import '../data_source/remote/add_ons_remote_data_source.dart';

class ServiceRequestsRepositoryImpl implements ServiceRequestsRepo {
  final VisitsRemoteDataSource visitsDS;
  final AddOnsRemoteDataSource addOnsDS;

  ServiceRequestsRepositoryImpl({
    required this.visitsDS,
    required this.addOnsDS,
  });

  @override
  Future<Result<ServiceRequestResModel>> createServiceRequest({required Map<String, dynamic> body, String? idempotencyKey}) =>
      _safeCall(() => visitsDS.createServiceRequest(body: body, idempotencyKey: idempotencyKey));

  @override
  Future<Result<ServiceRequestOptionsResModel>> getServiceRequestOptions() => _safeCall(visitsDS.getServiceRequestOptions);

  @override
  Future<Result<UploadUrlResModel>> getPhotoUploadUrl({required String clientUuid}) =>
      _safeCall(() => addOnsDS.getPhotoUploadUrl(clientUuid: clientUuid));

  @override
  Future<Result<void>> uploadPhotoBytes({required String uploadUrl, required List<int> bytes}) =>
      _safeCall(() => addOnsDS.uploadPhotoBytes(uploadUrl: uploadUrl, bytes: bytes));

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