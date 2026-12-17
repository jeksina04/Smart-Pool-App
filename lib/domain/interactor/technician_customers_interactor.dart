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

class CreateTechnicianCustomer {
  final TechnicianRoutesRepo _repo;

  CreateTechnicianCustomer(this._repo);

  Future<CreateTechnicianCustomerResModel> call({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) {
    return _repo.createCustomer(
      body: body,
      idempotencyKey: idempotencyKey,
    );
  }
}
