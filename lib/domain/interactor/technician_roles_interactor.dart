import '../model/technician_roles_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianRoles {
  final TechnicianRoutesRepo _repo;

  GetTechnicianRoles(this._repo);

  Future<TechnicianRolesResModel> call() {
    return _repo.getRoles();
  }
}
