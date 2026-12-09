import '../model/technician_customers_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianCustomers {
  final TechnicianRoutesRepo _repo;

  GetTechnicianCustomers(this._repo);

  Future<TechnicianCustomersResModel> call({
    String status = 'all',
    String? search,
    bool onMyRoute = false,
  }) {
    return _repo.getCustomers(
      status: status,
      search: search,
      onMyRoute: onMyRoute,
    );
  }
}
