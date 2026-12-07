import '../model/technician_notifications_model.dart';
import '../repo/technician_routes_repo.dart';

class MarkAllTechnicianNotificationsRead {
  final TechnicianRoutesRepo _repo;

  MarkAllTechnicianNotificationsRead(this._repo);

  Future<TechnicianNotificationsReadResModel> call({
    String? through,
    String? idempotencyKey,
  }) =>
      _repo.markAllNotificationsRead(
        through: through,
        idempotencyKey: idempotencyKey,
      );

  Future<TechnicianNotificationsReadResModel> invoke({
    String? through,
    String? idempotencyKey,
  }) =>
      call(through: through, idempotencyKey: idempotencyKey);
}
