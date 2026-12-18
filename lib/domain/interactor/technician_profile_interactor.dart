import '../model/technician_profile_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianProfile {
  final TechnicianRoutesRepo _repo;

  GetTechnicianProfile(this._repo);

  Future<TechnicianProfileResModel> call() => _repo.getProfile();

  Future<TechnicianProfileResModel> invoke() => _repo.getProfile();
}

class PatchTechnicianProfile {
  final TechnicianRoutesRepo _repo;

  PatchTechnicianProfile(this._repo);

  Future<TechnicianProfileResModel> call({
    required Map<String, dynamic> fields,
    String? idempotencyKey,
  }) =>
      _repo.patchProfile(
        fields: fields,
        idempotencyKey: idempotencyKey,
      );
}

class SaveTechnicianProfilePhoto {
  final TechnicianRoutesRepo _repo;

  SaveTechnicianProfilePhoto(this._repo);

  Future<TechnicianProfilePhotoResModel> call({
    required String storageKey,
    String? idempotencyKey,
  }) =>
      _repo.saveProfilePhoto(
        storageKey: storageKey,
        idempotencyKey: idempotencyKey,
      );
}
