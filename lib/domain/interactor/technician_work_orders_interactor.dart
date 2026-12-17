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

class CreateTechnicianWorkOrder {
  final TechnicianRoutesRepo _repo;

  CreateTechnicianWorkOrder(this._repo);

  Future<CreateTechnicianWorkOrderResModel> call({
    required String customerId,
    required String workType,
    required String description,
    int? roughPriceInCents,
    required bool needsQuoteFirst,
    List<String>? photoKeys,
    String? idempotencyKey,
  }) {
    return _repo.createWorkOrder(
      customerId: customerId,
      workType: workType,
      description: description,
      roughPriceInCents: roughPriceInCents,
      needsQuoteFirst: needsQuoteFirst,
      photoKeys: photoKeys,
      idempotencyKey: idempotencyKey,
    );
  }
}
