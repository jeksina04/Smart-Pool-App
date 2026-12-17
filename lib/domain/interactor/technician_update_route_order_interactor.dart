import '../model/technician_optimize_route_model.dart';
import '../repo/technician_routes_repo.dart';

class UpdateTechnicianRouteOrder {
  final TechnicianRoutesRepo _repo;

  UpdateTechnicianRouteOrder(this._repo);

  Future<TechnicianUpdateRouteOrderResModel> call(
    String routeId,
    List<String> stopIds,
  ) {
    return _repo.updateRouteOrder(routeId, stopIds);
  }
}
