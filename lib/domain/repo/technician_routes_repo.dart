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
import 'technician_routes_data_source.dart';

class TechnicianRoutesRepo {
  final TechnicianRoutesDataSource dataSource;

  TechnicianRoutesRepo(this.dataSource);

  Future<TechnicianTodayRoutesResModel> getTodayRoutes() {
    return dataSource.getTodayRoutes();
  }

  Future<TechnicianBadgesResModel> getBadges() {
    return dataSource.getBadges();
  }

  Future<TechnicianProfileResModel> getProfile() {
    return dataSource.getProfile();
  }

  Future<TechnicianProfileResModel> patchProfile({
    required Map<String, dynamic> fields,
    String? idempotencyKey,
  }) {
    return dataSource.patchProfile(
      fields: fields,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianNotificationsResModel> getNotifications({int limit = 50}) {
    return dataSource.getNotifications(limit: limit);
  }

  Future<TechnicianNotificationsReadResModel> markAllNotificationsRead({
    String? through,
    String? idempotencyKey,
  }) {
    return dataSource.markAllNotificationsRead(
      through: through,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianWorkOrdersResModel> getWorkOrders({String tab = 'open'}) {
    return dataSource.getWorkOrders(tab: tab);
  }

  Future<TechnicianCurrentShiftResModel> getCurrentShift() {
    return dataSource.getCurrentShift();
  }

  Future<TechnicianOptimizeRouteResModel> optimizeRoute(String routeId) {
    return dataSource.optimizeRoute(routeId);
  }

  Future<TechnicianUpdateRouteOrderResModel> updateRouteOrder(
    String routeId,
    List<String> stopIds,
  ) {
    return dataSource.updateRouteOrder(routeId, stopIds);
  }

  Future<TechnicianCurrentShiftResModel> clockInShift({
    required String deviceModel,
    String? idempotencyKey,
  }) {
    return dataSource.clockInShift(
      deviceModel: deviceModel,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianLocationResModel> sendLocation({
    required double lat,
    required double lng,
    required num accuracyMeters,
    required String capturedAt,
    String? idempotencyKey,
  }) {
    return dataSource.sendLocation(
      lat: lat,
      lng: lng,
      accuracyMeters: accuracyMeters,
      capturedAt: capturedAt,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianCurrentShiftResModel> shiftBreak({
    required String action,
    String? reason,
    String? idempotencyKey,
  }) {
    return dataSource.shiftBreak(
      action: action,
      reason: reason,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianEndOfDayResModel> getEndOfDay() {
    return dataSource.getEndOfDay();
  }

  Future<TechnicianEndOfDayResModel> clockOutShift({
    String? idempotencyKey,
  }) {
    return dataSource.clockOutShift(idempotencyKey: idempotencyKey);
  }

  Future<TechnicianSyncFlushResModel> flushSyncQueue({
    required String deviceId,
    required int cursor,
    required int queueRemaining,
    required List<Map<String, dynamic>> items,
    String? idempotencyKey,
  }) {
    return dataSource.flushSyncQueue(
      deviceId: deviceId,
      cursor: cursor,
      queueRemaining: queueRemaining,
      items: items,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianVisitDetailResModel> getVisitDetail(String visitId) {
    return dataSource.getVisitDetail(visitId);
  }

  Future<TechnicianVisitDetailResModel> patchVisitChecklist({
    required String visitId,
    required List<Map<String, dynamic>> checklistItems,
    String? ifMatchEtag,
    String? idempotencyKey,
  }) {
    return dataSource.patchVisitChecklist(
      visitId: visitId,
      checklistItems: checklistItems,
      ifMatchEtag: ifMatchEtag,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianWaterLsiResModel> calculateWaterLsi({
    required double ph,
    required num temperatureF,
    required num calciumHardness,
    required num totalAlkalinity,
    required num cya,
    num? salt,
    String? idempotencyKey,
  }) {
    return dataSource.calculateWaterLsi(
      ph: ph,
      temperatureF: temperatureF,
      calciumHardness: calciumHardness,
      totalAlkalinity: totalAlkalinity,
      cya: cya,
      salt: salt,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianDosageResModel> getDosageRecommendation({
    required String visitId,
    required List<Map<String, dynamic>> readings,
    num? waterTempF,
    String? idempotencyKey,
  }) {
    return dataSource.getDosageRecommendation(
      visitId: visitId,
      readings: readings,
      waterTempF: waterTempF,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianOnMyWayResModel> sendOnMyWay({
    required String visitId,
    int etaMinutes = 12,
    String channel = 'sms',
    String? idempotencyKey,
  }) {
    return dataSource.sendOnMyWay(
      visitId: visitId,
      etaMinutes: etaMinutes,
      channel: channel,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianPoolEquipmentResModel> getPoolEquipment(String poolId) {
    return dataSource.getPoolEquipment(poolId);
  }

  Future<TechnicianEquipmentDetailResModel> getEquipmentDetail(
      String equipmentId) {
    return dataSource.getEquipmentDetail(equipmentId);
  }

  Future<TechnicianPoolHealthResModel> getPoolHealth(String poolId) {
    return dataSource.getPoolHealth(poolId);
  }

  Future<TechnicianVisitBriefResModel> getVisitBrief(String visitId) {
    return dataSource.getVisitBrief(visitId);
  }

  Future<TechnicianVisitStartResModel> startVisit({
    required String visitId,
    String? idempotencyKey,
  }) {
    return dataSource.startVisit(
      visitId: visitId,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianCustomersResModel> getCustomers({
    String status = 'all',
    String? search,
    bool onMyRoute = false,
  }) {
    return dataSource.getCustomers(
      status: status,
      search: search,
      onMyRoute: onMyRoute,
    );
  }

  Future<TechnicianCustomerDetailResModel> getCustomerDetail(
      String customerId) {
    return dataSource.getCustomerDetail(customerId);
  }

  Future<TechnicianCustomerVisitsResModel> getCustomerVisits({
    required String customerId,
    String range = 'last4',
    int? limit,
    String? before,
  }) {
    return dataSource.getCustomerVisits(
      customerId: customerId,
      range: range,
      limit: limit,
      before: before,
    );
  }

  Future<TechnicianVisitReportResModel> getVisitReport(String visitId) {
    return dataSource.getVisitReport(visitId);
  }

  Future<CountriesResModel> getCountries() {
    return dataSource.getCountries();
  }

  Future<ZipcodeLookupResModel> lookupZipcode(String code) {
    return dataSource.lookupZipcode(code);
  }

  Future<StatesResModel> getStates({required String country}) {
    return dataSource.getStates(country: country);
  }

  Future<CitiesResModel> getCities({
    required String country,
    String? state,
    String? query,
    int limit = 20,
  }) {
    return dataSource.getCities(
      country: country,
      state: state,
      query: query,
      limit: limit,
    );
  }

  Future<TechnicianRolesResModel> getRoles() {
    return dataSource.getRoles();
  }
}

