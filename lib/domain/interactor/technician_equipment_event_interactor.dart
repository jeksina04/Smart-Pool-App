import '../model/technician_equipment_detail_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianUploadUrl {
  final TechnicianRoutesRepo _repo;

  GetTechnicianUploadUrl(this._repo);

  Future<TechnicianUploadUrlResModel> call({
    required String purpose,
    required String mimeType,
    required String clientUuid,
    String? idempotencyKey,
  }) {
    return _repo.getTechnicianUploadUrl(
      purpose: purpose,
      mimeType: mimeType,
      clientUuid: clientUuid,
      idempotencyKey: idempotencyKey,
    );
  }
}

class UploadFileToSignedUrl {
  final TechnicianRoutesRepo _repo;

  UploadFileToSignedUrl(this._repo);

  Future<void> call({
    required String uploadUrl,
    required List<int> bytes,
    required Map<String, String> headers,
  }) {
    return _repo.uploadFileToSignedUrl(
      uploadUrl: uploadUrl,
      bytes: bytes,
      headers: headers,
    );
  }
}

class LogTechnicianEquipmentEvent {
  final TechnicianRoutesRepo _repo;

  LogTechnicianEquipmentEvent(this._repo);

  Future<TechnicianEquipmentEventResModel> call({
    required String equipmentId,
    required String type,
    required String condition,
    Map<String, dynamic>? reading,
    String? note,
    String? photoKey,
    String? idempotencyKey,
  }) {
    return _repo.logEquipmentEvent(
      equipmentId: equipmentId,
      type: type,
      condition: condition,
      reading: reading,
      note: note,
      photoKey: photoKey,
      idempotencyKey: idempotencyKey,
    );
  }
}
