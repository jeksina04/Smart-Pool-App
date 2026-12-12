import '../model/technician_visit_media_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianVisitMedia {
  final TechnicianRoutesRepo _repo;

  GetTechnicianVisitMedia(this._repo);

  Future<VisitMediaListResModel> call(String visitId) =>
      _repo.getVisitMedia(visitId);
}

class GetTechnicianMediaUploadUrl {
  final TechnicianRoutesRepo _repo;

  GetTechnicianMediaUploadUrl(this._repo);

  Future<MediaUploadUrlResModel> call({
    required String visitId,
    required String clientUuid,
    required String mimeType,
    String? idempotencyKey,
  }) =>
      _repo.getMediaUploadUrl(
        visitId: visitId,
        clientUuid: clientUuid,
        mimeType: mimeType,
        idempotencyKey: idempotencyKey,
      );
}

class UploadMediaBytesToSignedUrl {
  final TechnicianRoutesRepo _repo;

  UploadMediaBytesToSignedUrl(this._repo);

  Future<String?> call({
    required String uploadUrl,
    required List<int> bytes,
    required String contentType,
  }) =>
      _repo.uploadMediaBytesToSignedUrl(
        uploadUrl: uploadUrl,
        bytes: bytes,
        contentType: contentType,
      );
}

class ConfirmTechnicianVisitMedia {
  final TechnicianRoutesRepo _repo;

  ConfirmTechnicianVisitMedia(this._repo);

  Future<VisitMediaConfirmResModel> call({
    required String visitId,
    required String storageKey,
    required String mimeType,
    required String checksumSha256,
    required String clientUuid,
    required String subject,
    String? idempotencyKey,
  }) =>
      _repo.confirmVisitMedia(
        visitId: visitId,
        storageKey: storageKey,
        mimeType: mimeType,
        checksumSha256: checksumSha256,
        clientUuid: clientUuid,
        subject: subject,
        idempotencyKey: idempotencyKey,
      );
}

class InitiateTechnicianMultipartMediaUpload {
  final TechnicianRoutesRepo _repo;

  InitiateTechnicianMultipartMediaUpload(this._repo);

  Future<MultipartInitiateResModel> call({
    required String visitId,
    required String clientUuid,
    required int durationSeconds,
    required int estimatedBytes,
    required String mimeType,
    required String subject,
    String? idempotencyKey,
  }) =>
      _repo.initiateMultipartMediaUpload(
        visitId: visitId,
        clientUuid: clientUuid,
        durationSeconds: durationSeconds,
        estimatedBytes: estimatedBytes,
        mimeType: mimeType,
        subject: subject,
        idempotencyKey: idempotencyKey,
      );
}

class GetTechnicianMultipartPartUrl {
  final TechnicianRoutesRepo _repo;

  GetTechnicianMultipartPartUrl(this._repo);

  Future<MultipartPartUrlResModel> call({
    required String uploadId,
    required int partNumber,
    String? idempotencyKey,
  }) =>
      _repo.getMultipartPartUrl(
        uploadId: uploadId,
        partNumber: partNumber,
        idempotencyKey: idempotencyKey,
      );
}

class CompleteTechnicianMultipartMediaUpload {
  final TechnicianRoutesRepo _repo;

  CompleteTechnicianMultipartMediaUpload(this._repo);

  Future<VisitMediaConfirmResModel> call({
    required String uploadId,
    required List<Map<String, dynamic>> parts,
    required String checksumSha256,
    String? idempotencyKey,
  }) =>
      _repo.completeMultipartMediaUpload(
        uploadId: uploadId,
        parts: parts,
        checksumSha256: checksumSha256,
        idempotencyKey: idempotencyKey,
      );
}

class AbortTechnicianMultipartMediaUpload {
  final TechnicianRoutesRepo _repo;

  AbortTechnicianMultipartMediaUpload(this._repo);

  Future<MultipartAbortResModel> call({
    required String uploadId,
    String? idempotencyKey,
  }) =>
      _repo.abortMultipartMediaUpload(
        uploadId: uploadId,
        idempotencyKey: idempotencyKey,
      );
}
