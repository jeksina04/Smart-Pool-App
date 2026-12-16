import '../model/technician_sync_status_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianSyncStatus {
  final TechnicianRoutesRepo _repo;

  GetTechnicianSyncStatus(this._repo);

  Future<TechnicianSyncStatusResModel> call({
    required String deviceId,
  }) {
    return _repo.getSyncStatus(deviceId: deviceId);
  }
}

class GetTechnicianDevices {
  final TechnicianRoutesRepo _repo;

  GetTechnicianDevices(this._repo);

  Future<TechnicianDevicesResModel> call() {
    return _repo.getDevices();
  }
}

class RegisterTechnicianDevice {
  final TechnicianRoutesRepo _repo;

  RegisterTechnicianDevice(this._repo);

  Future<TechnicianRegisterDeviceResModel> call({
    required String deviceId,
    required String platform,
    required String deviceModel,
    required String appVersion,
    String? pushToken,
    required bool isPrimaryForRoute,
    String? idempotencyKey,
  }) {
    return _repo.registerDevice(
      deviceId: deviceId,
      platform: platform,
      deviceModel: deviceModel,
      appVersion: appVersion,
      pushToken: pushToken,
      isPrimaryForRoute: isPrimaryForRoute,
      idempotencyKey: idempotencyKey,
    );
  }
}
