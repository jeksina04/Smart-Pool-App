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

class GetTechnicianWorkOrderDetail {
  final TechnicianRoutesRepo _repo;

  GetTechnicianWorkOrderDetail(this._repo);

  Future<TechnicianWorkOrderDetailResModel> call(String workOrderId) =>
      _repo.getWorkOrderDetail(workOrderId);
}

class AddTechnicianWorkOrderPhoto {
  final TechnicianRoutesRepo _repo;

  AddTechnicianWorkOrderPhoto(this._repo);

  Future<TechnicianWorkOrderPhotosResModel> call({
    required String workOrderId,
    required String storageKey,
    String? idempotencyKey,
  }) {
    return _repo.addWorkOrderPhoto(
      workOrderId: workOrderId,
      storageKey: storageKey,
      idempotencyKey: idempotencyKey,
    );
  }
}

class ToggleTechnicianWorkOrderChecklist {
  final TechnicianRoutesRepo _repo;

  ToggleTechnicianWorkOrderChecklist(this._repo);

  Future<TechnicianWorkOrderDetailResModel> call({
    required String workOrderId,
    required String itemId,
    required bool done,
    String? idempotencyKey,
  }) {
    return _repo.toggleWorkOrderChecklistItem(
      workOrderId: workOrderId,
      itemId: itemId,
      done: done,
      idempotencyKey: idempotencyKey,
    );
  }
}

class CompleteTechnicianWorkOrder {
  final TechnicianRoutesRepo _repo;

  CompleteTechnicianWorkOrder(this._repo);

  Future<TechnicianWorkOrderDetailResModel> call({
    required String workOrderId,
    String? note,
    String? idempotencyKey,
  }) {
    return _repo.completeWorkOrder(
      workOrderId: workOrderId,
      note: note,
      idempotencyKey: idempotencyKey,
    );
  }
}
