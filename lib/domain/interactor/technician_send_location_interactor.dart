import '../model/technician_location_model.dart';
import '../repo/technician_routes_repo.dart';

class SendTechnicianLocation {
  final TechnicianRoutesRepo _repo;

  SendTechnicianLocation(this._repo);

  Future<TechnicianLocationResModel> call({
    required double lat,
    required double lng,
    required num accuracyMeters,
    required String capturedAt,
    String? idempotencyKey,
  }) {
    return _repo.sendLocation(
      lat: lat,
      lng: lng,
      accuracyMeters: accuracyMeters,
      capturedAt: capturedAt,
      idempotencyKey: idempotencyKey,
    );
  }
}
