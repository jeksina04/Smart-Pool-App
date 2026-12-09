import '../model/technician_customer_detail_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianCustomerDetail {
  final TechnicianRoutesRepo _repo;

  GetTechnicianCustomerDetail(this._repo);

  Future<TechnicianCustomerDetailResModel> call(String customerId) {
    return _repo.getCustomerDetail(customerId);
  }
}
