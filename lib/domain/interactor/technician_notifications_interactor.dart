import '../model/technician_notifications_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianNotifications {
  final TechnicianRoutesRepo _repo;

  GetTechnicianNotifications(this._repo);

  Future<TechnicianNotificationsResModel> call({int limit = 50}) =>
      _repo.getNotifications(limit: limit);

  Future<TechnicianNotificationsResModel> invoke({int limit = 50}) =>
      call(limit: limit);
}
