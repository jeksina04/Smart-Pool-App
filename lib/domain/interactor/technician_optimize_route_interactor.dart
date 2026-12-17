import '../model/technician_optimize_route_model.dart';
import '../repo/technician_routes_repo.dart';

class OptimizeTechnicianRoute {
  final TechnicianRoutesRepo _repo;

  OptimizeTechnicianRoute(this._repo);

  Future<TechnicianOptimizeRouteResModel> call(String routeId) {
    return _repo.optimizeRoute(routeId);
  }
}
