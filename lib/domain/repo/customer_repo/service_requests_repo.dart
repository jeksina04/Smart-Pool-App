import '../../../core/error/result.dart';
import '../../model/customer_model/service_request_model.dart';

abstract class ServiceRequestsRepo {
  Future<Result<ServiceRequestResModel>> createServiceRequest({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  });

  Future<Result<ServiceRequestOptionsResModel>> getServiceRequestOptions();

  Future<Result<UploadUrlResModel>> getPhotoUploadUrl({
    required String clientUuid,
  });

  Future<Result<void>> uploadPhotoBytes({
    required String uploadUrl,
    required List<int> bytes,
  });
}