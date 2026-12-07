import '../model/technician_badges_model.dart';
import '../model/technician_current_shift_model.dart';
import '../model/technician_end_of_day_model.dart';
import '../model/technician_equipment_detail_model.dart';
import '../model/technician_location_model.dart';
import '../model/technician_notifications_model.dart';
import '../model/technician_on_my_way_model.dart';
import '../model/technician_optimize_route_model.dart';
import '../model/technician_pool_equipment_model.dart';
import '../model/technician_pool_health_model.dart';
import '../model/technician_profile_model.dart';
import '../model/technician_sync_flush_model.dart';
import '../model/technician_today_routes_model.dart';
import '../model/technician_visit_brief_model.dart';
import '../model/technician_visit_detail_model.dart';
import '../model/technician_visit_start_model.dart';
import '../model/technician_work_orders_model.dart';

abstract class TechnicianRoutesDataSource {
  Future<TechnicianTodayRoutesResModel> getTodayRoutes();
  Future<TechnicianBadgesResModel> getBadges();
  Future<TechnicianProfileResModel> getProfile();
  Future<TechnicianNotificationsResModel> getNotifications({int limit = 50});
  Future<TechnicianNotificationsReadResModel> markAllNotificationsRead({
    String? through,
    String? idempotencyKey,
  });
  Future<TechnicianWorkOrdersResModel> getWorkOrders({String tab = 'open'});
  Future<TechnicianCurrentShiftResModel> getCurrentShift();
  Future<TechnicianOptimizeRouteResModel> optimizeRoute(String routeId);
  Future<TechnicianUpdateRouteOrderResModel> updateRouteOrder(
    String routeId,
    List<String> stopIds,
  );
  Future<TechnicianCurrentShiftResModel> clockInShift({
    required String deviceModel,
    String? idempotencyKey,
  });
  Future<TechnicianLocationResModel> sendLocation({
    required double lat,
    required double lng,
    required num accuracyMeters,
    required String capturedAt,
    String? idempotencyKey,
  });
  Future<TechnicianCurrentShiftResModel> shiftBreak({
    required String action,
    String? reason,
    String? idempotencyKey,
  });
  Future<TechnicianEndOfDayResModel> getEndOfDay();
  Future<TechnicianEndOfDayResModel> clockOutShift({
    String? idempotencyKey,
  });
  Future<TechnicianSyncFlushResModel> flushSyncQueue({
    required String deviceId,
    required int cursor,
    required int queueRemaining,
    required List<Map<String, dynamic>> items,
    String? idempotencyKey,
  });
  Future<TechnicianVisitDetailResModel> getVisitDetail(String visitId);
  Future<TechnicianOnMyWayResModel> sendOnMyWay({
    required String visitId,
    required int etaMinutes,
    required String channel,
    String? idempotencyKey,
  });
  Future<TechnicianPoolEquipmentResModel> getPoolEquipment(String poolId);
  Future<TechnicianEquipmentDetailResModel> getEquipmentDetail(
      String equipmentId);
  Future<TechnicianPoolHealthResModel> getPoolHealth(String poolId);
  Future<TechnicianVisitBriefResModel> getVisitBrief(String visitId);
  Future<TechnicianVisitStartResModel> startVisit({
    required String visitId,
    String? idempotencyKey,
  });
}

