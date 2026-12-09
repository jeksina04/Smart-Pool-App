import '../model/technician_customer_visits_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianCustomerVisits {
  final TechnicianRoutesRepo _repo;

  GetTechnicianCustomerVisits(this._repo);

  Future<TechnicianCustomerVisitsResModel> call({
    required String customerId,
    String range = 'last4',
    int? limit,
    String? before,
  }) {
    return _repo.getCustomerVisits(
      customerId: customerId,
      range: range,
      limit: limit,
      before: before,
    );
  }
}
