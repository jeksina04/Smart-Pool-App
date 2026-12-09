import 'package:dio/dio.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/model/countries_model.dart';
import 'package:flutter_skeleton/domain/model/location_lookup_model.dart';
import 'package:flutter_skeleton/domain/model/technician_roles_model.dart';
import 'package:flutter_skeleton/domain/model/technician_badges_model.dart';
import 'package:flutter_skeleton/domain/model/technician_current_shift_model.dart';
import 'package:flutter_skeleton/domain/model/technician_customer_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_customer_visits_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_report_model.dart';
import 'package:flutter_skeleton/domain/model/technician_customers_model.dart';
import 'package:flutter_skeleton/domain/model/technician_end_of_day_model.dart';
import 'package:flutter_skeleton/domain/model/technician_equipment_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_location_model.dart';
import 'package:flutter_skeleton/domain/model/technician_notifications_model.dart';
import 'package:flutter_skeleton/domain/model/technician_on_my_way_model.dart';
import 'package:flutter_skeleton/domain/model/technician_optimize_route_model.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_equipment_model.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_health_model.dart';
import 'package:flutter_skeleton/domain/model/technician_profile_model.dart';
import 'package:flutter_skeleton/domain/model/technician_sync_flush_model.dart';
import 'package:flutter_skeleton/domain/model/technician_today_routes_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_brief_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_start_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_tools_model.dart';
import 'package:flutter_skeleton/domain/model/technician_work_orders_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_data_source.dart';
import 'package:get_it/get_it.dart';

class TechnicianRoutesDataSourceImpl extends TechnicianRoutesDataSource with ApiCaller {
  @override
  Future<TechnicianTodayRoutesResModel> getTodayRoutes() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianTodayRoutes,
      ),
    );

    return TechnicianTodayRoutesResModel.fromJson(data);
  }

  @override
  Future<TechnicianBadgesResModel> getBadges() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianBadges,
      ),
    );

    return TechnicianBadgesResModel.fromJson(data);
  }

  @override
  Future<TechnicianProfileResModel> getProfile() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianProfile,
      ),
    );

    return TechnicianProfileResModel.fromJson(data);
  }

  @override
  Future<TechnicianProfileResModel> patchProfile({
    required Map<String, dynamic> fields,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.patch(
        url: api_constants.technicianProfile,
        data: fields,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return TechnicianProfileResModel.fromJson(data);
  }

  @override
  Future<TechnicianNotificationsResModel> getNotifications({
    int limit = 50,
  }) async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianNotifications,
        queryParams: {'limit': limit},
      ),
    );

    return TechnicianNotificationsResModel.fromJson(data);
  }

  @override
  Future<TechnicianNotificationsReadResModel> markAllNotificationsRead({
    String? through,
    String? idempotencyKey,
  }) async {
    final body = <String, dynamic>{
      if (through != null && through.trim().isNotEmpty)
        'through': through.trim(),
    };
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianNotificationsRead,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianNotificationsReadResModel.fromJson(data);
  }

  @override
  Future<TechnicianWorkOrdersResModel> getWorkOrders({
    String tab = 'open',
  }) async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianWorkOrders,
        queryParams: {'tab': tab},
      ),
    );

    return TechnicianWorkOrdersResModel.fromJson(data);
  }

  @override
  Future<TechnicianCurrentShiftResModel> getCurrentShift() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianCurrentShift,
      ),
    );

    return TechnicianCurrentShiftResModel.fromJson(data);
  }

  @override
  Future<TechnicianOptimizeRouteResModel> optimizeRoute(String routeId) async {
    var data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianRoutes}/$routeId/optimize',
        data: <String, dynamic>{},
      ),
    );

    return TechnicianOptimizeRouteResModel.fromJson(data);
  }

  @override
  Future<TechnicianUpdateRouteOrderResModel> updateRouteOrder(
    String routeId,
    List<String> stopIds,
  ) async {
    final url = '${api_constants.technicianRoutes}/$routeId/order';
    final body = {'stopIds': stopIds};

    Future<Response> sendOrderRequest() async {
      try {
        return await apiCaller.patch(url: url, data: body);
      } on DioException catch (e) {
        if (e.response?.statusCode == 404 || e.response?.statusCode == 405) {
          try {
            return await apiCaller.post(url: url, data: body);
          } on DioException catch (e2) {
            if (e2.response?.statusCode == 404 ||
                e2.response?.statusCode == 405) {
              return await apiCaller.put(url: url, data: body);
            }
            rethrow;
          }
        }
        rethrow;
      }
    }

    var data = await execute(sendOrderRequest());
    return TechnicianUpdateRouteOrderResModel.fromJson(data);
  }

  Map<String, dynamic>? _idempotencyHeaders(String? idempotencyKey) {
    if (idempotencyKey == null || idempotencyKey.isEmpty) return null;
    return {'Idempotency-Key': idempotencyKey};
  }

  @override
  Future<TechnicianCurrentShiftResModel> clockInShift({
    required String deviceModel,
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianClockIn,
        data: {'deviceModel': deviceModel},
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianCurrentShiftResModel.fromJson(data);
  }

  @override
  Future<TechnicianLocationResModel> sendLocation({
    required double lat,
    required double lng,
    required num accuracyMeters,
    required String capturedAt,
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianLocation,
        data: {
          'lat': lat,
          'lng': lng,
          'accuracyMeters': accuracyMeters,
          'capturedAt': capturedAt,
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianLocationResModel.fromJson(data);
  }

  @override
  Future<TechnicianCurrentShiftResModel> shiftBreak({
    required String action,
    String? reason,
    String? idempotencyKey,
  }) async {
    final body = <String, dynamic>{
      'action': action,
    };
    if (reason != null && reason.isNotEmpty) {
      body['reason'] = reason;
    }

    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianBreak,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianCurrentShiftResModel.fromJson(data);
  }

  @override
  Future<TechnicianEndOfDayResModel> getEndOfDay() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianEndOfDay,
      ),
    );

    return TechnicianEndOfDayResModel.fromJson(data);
  }

  @override
  Future<TechnicianEndOfDayResModel> clockOutShift({
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianClockOut,
        data: <String, dynamic>{},
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianEndOfDayResModel.fromJson(data);
  }

  @override
  Future<TechnicianSyncFlushResModel> flushSyncQueue({
    required String deviceId,
    required int cursor,
    required int queueRemaining,
    required List<Map<String, dynamic>> items,
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianSyncFlush,
        data: {
          'deviceId': deviceId,
          'cursor': cursor,
          'queueRemaining': queueRemaining,
          'items': items,
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianSyncFlushResModel.fromJson(data);
  }

  TechnicianVisitDetailResModel _parseAndCacheVisitDetailResponse(
    Response? response,
    String visitId,
  ) {
    final raw = response?.data;
    final headerEtag = response?.headers.value('etag');
    final model = raw is Map
        ? TechnicianVisitDetailResModel.fromJson(
            Map<String, dynamic>.from(raw),
            headerEtag: headerEtag,
          )
        : TechnicianVisitDetailResModel(etag: headerEtag);
    final resolvedEtag = model.etag ?? model.data?.etag;
    GetIt.I.get<StorageService>().saveVisitDetailSession(
          visitId,
          model.data,
          etag: resolvedEtag,
        );
    return model;
  }

  @override
  Future<TechnicianVisitDetailResModel> getVisitDetail(String visitId) async {
    final response = await executeResponse(
      apiCaller.get(
        url: '${api_constants.technicianVisits}/$visitId',
      ),
    );
    return _parseAndCacheVisitDetailResponse(response, visitId);
  }

  @override
  Future<TechnicianVisitDetailResModel> patchVisitChecklist({
    required String visitId,
    required List<Map<String, dynamic>> checklistItems,
    String? ifMatchEtag,
    String? idempotencyKey,
  }) async {
    final storage = GetIt.I.get<StorageService>();
    final effectiveEtag =
        (ifMatchEtag != null && ifMatchEtag.trim().isNotEmpty)
            ? ifMatchEtag.trim()
            : storage.getVisitEtag(visitId);
    final headers = <String, dynamic>{
      if (effectiveEtag != null && effectiveEtag.isNotEmpty)
        'If-Match': effectiveEtag,
      ...?_idempotencyHeaders(idempotencyKey),
    };
    final response = await executeResponse(
      apiCaller.patch(
        url: '${api_constants.technicianVisits}/$visitId',
        data: <String, dynamic>{'checklistItems': checklistItems},
        headers: headers,
      ),
    );
    return _parseAndCacheVisitDetailResponse(response, visitId);
  }

  @override
  Future<TechnicianWaterLsiResModel> calculateWaterLsi({
    required double ph,
    required num temperatureF,
    required num calciumHardness,
    required num totalAlkalinity,
    required num cya,
    num? salt,
    String? idempotencyKey,
  }) async {
    final body = <String, dynamic>{
      'ph': ph,
      'temperatureF': temperatureF,
      'calciumHardness': calciumHardness,
      'totalAlkalinity': totalAlkalinity,
      'cya': cya,
      if (salt != null) 'salt': salt,
    };
    final data = await execute(
      apiCaller.post(
        url: api_constants.technicianToolsLsi,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return TechnicianWaterLsiResModel.fromJson(data);
  }

  @override
  Future<TechnicianDosageResModel> getDosageRecommendation({
    required String visitId,
    required List<Map<String, dynamic>> readings,
    num? waterTempF,
    String? idempotencyKey,
  }) async {
    final body = <String, dynamic>{
      'readings': readings,
      if (waterTempF != null) 'waterTempF': waterTempF,
    };
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianVisits}/$visitId/dosage',
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return TechnicianDosageResModel.fromJson(data);
  }

  @override
  Future<TechnicianOnMyWayResModel> sendOnMyWay({
    required String visitId,
    required int etaMinutes,
    required String channel,
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianVisits}/$visitId/on-my-way',
        data: {
          'etaMinutes': etaMinutes,
          'channel': channel,
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianOnMyWayResModel.fromJson(data);
  }

  @override
  Future<TechnicianPoolEquipmentResModel> getPoolEquipment(
      String poolId) async {
    var data = await execute(
      apiCaller.get(
        url: '${api_constants.technicianPools}/$poolId/equipment',
      ),
    );

    return TechnicianPoolEquipmentResModel.fromJson(data);
  }

  @override
  Future<TechnicianEquipmentDetailResModel> getEquipmentDetail(
      String equipmentId) async {
    var data = await execute(
      apiCaller.get(
        url: '${api_constants.technicianEquipment}/$equipmentId',
      ),
    );

    return TechnicianEquipmentDetailResModel.fromJson(data);
  }

  @override
  Future<TechnicianPoolHealthResModel> getPoolHealth(String poolId) async {
    var data = await execute(
      apiCaller.get(
        url: '${api_constants.technicianPools}/$poolId/health',
      ),
    );

    return TechnicianPoolHealthResModel.fromJson(data);
  }

  @override
  Future<TechnicianVisitBriefResModel> getVisitBrief(String visitId) async {
    var data = await execute(
      apiCaller.get(
        url: '${api_constants.technicianVisits}/$visitId/brief',
      ),
    );

    return TechnicianVisitBriefResModel.fromJson(data);
  }

  @override
  Future<TechnicianVisitStartResModel> startVisit({
    required String visitId,
    String? idempotencyKey,
  }) async {
    final response = await executeResponse(
      apiCaller.post(
        url: '${api_constants.technicianVisits}/$visitId/start',
        data: const <String, dynamic>{},
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    final raw = response?.data;
    final headerEtag = response?.headers.value('etag');
    final model = TechnicianVisitStartResModel.fromJson(
      raw,
      headerEtag: headerEtag,
    );
    final resolvedEtag = model.etag ?? model.data?.etag;
    GetIt.I.get<StorageService>().updateVisitStartSession(
          visitId,
          status: model.data?.status,
          arrivedAt: model.data?.arrivedAt,
          etag: resolvedEtag,
        );
    return model;
  }

  @override
  Future<TechnicianCustomersResModel> getCustomers({
    String status = 'all',
    String? search,
    bool onMyRoute = false,
  }) async {
    final query = <String, dynamic>{
      'status': status,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (onMyRoute) 'onMyRoute': true,
    };
    final data = await execute(
      apiCaller.get(
        url: api_constants.technicianCustomers,
        queryParams: query,
      ),
    );
    return TechnicianCustomersResModel.fromJson(data);
  }

  @override
  Future<TechnicianCustomerDetailResModel> getCustomerDetail(
      String customerId) async {
    final data = await execute(
      apiCaller.get(
        url: '${api_constants.technicianCustomers}/$customerId',
      ),
    );
    return TechnicianCustomerDetailResModel.fromJson(data);
  }

  @override
  Future<TechnicianCustomerVisitsResModel> getCustomerVisits({
    required String customerId,
    String range = 'last4',
    int? limit,
    String? before,
  }) async {
    final query = <String, dynamic>{
      'range': range,
      if (limit != null) 'limit': limit,
      if (before != null && before.trim().isNotEmpty) 'before': before.trim(),
    };
    final data = await execute(
      apiCaller.get(
        url: '${api_constants.technicianCustomers}/$customerId/visits',
        queryParams: query,
      ),
    );
    return TechnicianCustomerVisitsResModel.fromJson(data);
  }

  @override
  Future<TechnicianVisitReportResModel> getVisitReport(String visitId) async {
    final data = await execute(
      apiCaller.get(
        url: '${api_constants.technicianVisits}/$visitId/report',
      ),
    );
    return TechnicianVisitReportResModel.fromJson(data);
  }

  @override
  Future<CountriesResModel> getCountries() async {
    final data = await execute(
      apiCaller.get(url: api_constants.countries),
      redirectOnUnauthorized: false,
    );
    return CountriesResModel.fromJson(data);
  }

  @override
  Future<ZipcodeLookupResModel> lookupZipcode(String code) async {
    final data = await execute(
      apiCaller.get(
        url: api_constants.zipcodeLookup,
        queryParams: <String, dynamic>{'code': code.trim()},
      ),
      redirectOnUnauthorized: false,
    );
    return ZipcodeLookupResModel.fromJson(data);
  }

  @override
  Future<StatesResModel> getStates({required String country}) async {
    final data = await execute(
      apiCaller.get(
        url: api_constants.states,
        queryParams: <String, dynamic>{'country': country.trim().toUpperCase()},
      ),
      redirectOnUnauthorized: false,
    );
    return StatesResModel.fromJson(data);
  }

  @override
  Future<CitiesResModel> getCities({
    required String country,
    String? state,
    String? query,
    int limit = 20,
  }) async {
    final params = <String, dynamic>{
      'country': country.trim().toUpperCase(),
      if (state != null && state.trim().isNotEmpty)
        'state': state.trim().toUpperCase(),
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      'limit': limit,
    };
    final data = await execute(
      apiCaller.get(
        url: api_constants.cities,
        queryParams: params,
      ),
      redirectOnUnauthorized: false,
    );
    return CitiesResModel.fromJson(data);
  }

  @override
  Future<TechnicianRolesResModel> getRoles() async {
    final data = await execute(
      apiCaller.get(url: api_constants.technicianRoles),
    );
    return TechnicianRolesResModel.fromJson(data);
  }
}

