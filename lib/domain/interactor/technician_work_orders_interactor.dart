import '../model/technician_work_orders_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianWorkOrders {
  final TechnicianRoutesRepo _repo;

  GetTechnicianWorkOrders(this._repo);

  Future<TechnicianWorkOrdersResModel> call({String tab = 'open'}) =>
      _repo.getWorkOrders(tab: tab);

  Future<TechnicianWorkOrdersResModel> invoke({String tab = 'open'}) =>
      call(tab: tab);
}
