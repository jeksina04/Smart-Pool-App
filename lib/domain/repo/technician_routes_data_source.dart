import '../model/countries_model.dart';
import '../model/location_lookup_model.dart';
import '../model/technician_roles_model.dart';
import '../model/technician_badges_model.dart';
import '../model/technician_current_shift_model.dart';
import '../model/technician_customer_detail_model.dart';
import '../model/technician_customer_visits_model.dart';
import '../model/technician_visit_report_model.dart';
import '../model/technician_customers_model.dart';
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
import '../model/technician_visit_tools_model.dart';
import '../model/technician_work_orders_model.dart';

abstract class TechnicianRoutesDataSource {
  Future<TechnicianTodayRoutesResModel> getTodayRoutes();
  Future<TechnicianBadgesResModel> getBadges();
  Future<TechnicianProfileResModel> getProfile();
  Future<TechnicianProfileResModel> patchProfile({
    required Map<String, dynamic> fields,
    String? idempotencyKey,
  });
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
  Future<TechnicianVisitDetailResModel> patchVisitChecklist({
    required String visitId,
    required List<Map<String, dynamic>> checklistItems,
    String? ifMatchEtag,
    String? idempotencyKey,
  });
  Future<TechnicianWaterLsiResModel> calculateWaterLsi({
    required double ph,
    required num temperatureF,
    required num calciumHardness,
    required num totalAlkalinity,
    required num cya,
    num? salt,
    String? idempotencyKey,
  });
  Future<TechnicianDosageResModel> getDosageRecommendation({
    required String visitId,
    required List<Map<String, dynamic>> readings,
    num? waterTempF,
    String? idempotencyKey,
  });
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
  Future<TechnicianCustomersResModel> getCustomers({
    String status = 'all',
    String? search,
    bool onMyRoute = false,
  });
  Future<TechnicianCustomerDetailResModel> getCustomerDetail(
      String customerId);
  Future<TechnicianCustomerVisitsResModel> getCustomerVisits({
    required String customerId,
    String range = 'last4',
    int? limit,
    String? before,
  });
  Future<TechnicianVisitReportResModel> getVisitReport(String visitId);
  Future<CountriesResModel> getCountries();
  Future<ZipcodeLookupResModel> lookupZipcode(String code);
  Future<StatesResModel> getStates({required String country});
  Future<CitiesResModel> getCities({
    required String country,
    String? state,
    String? query,
    int limit = 20,
  });
  Future<TechnicianRolesResModel> getRoles();
}

