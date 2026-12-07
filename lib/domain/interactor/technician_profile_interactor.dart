import '../model/technician_profile_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianProfile {
  final TechnicianRoutesRepo _repo;

  GetTechnicianProfile(this._repo);

  Future<TechnicianProfileResModel> call() => _repo.getProfile();

  Future<TechnicianProfileResModel> invoke() => _repo.getProfile();
}
