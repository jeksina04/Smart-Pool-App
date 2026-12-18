import 'dart:io';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/model/countries_model.dart';
import 'package:flutter_skeleton/domain/model/legal_documents_model.dart';
import 'package:flutter_skeleton/domain/model/location_lookup_model.dart';
import 'package:flutter_skeleton/domain/model/technician_roles_model.dart';
import 'package:flutter_skeleton/domain/model/technician_shopping_list_model.dart';
import 'package:flutter_skeleton/domain/model/technician_badges_model.dart';
import 'package:flutter_skeleton/domain/model/technician_current_shift_model.dart';
import 'package:flutter_skeleton/domain/model/technician_customer_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_customer_visits_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_report_model.dart';
import 'package:flutter_skeleton/domain/model/technician_customers_model.dart';
import 'package:flutter_skeleton/domain/model/technician_end_of_day_model.dart';
import 'package:flutter_skeleton/domain/model/technician_equipment_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_help_model.dart';
import 'package:flutter_skeleton/domain/model/technician_location_model.dart';
import 'package:flutter_skeleton/domain/model/technician_notifications_model.dart';
import 'package:flutter_skeleton/domain/model/technician_on_my_way_model.dart';
import 'package:flutter_skeleton/domain/model/technician_optimize_route_model.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_equipment_model.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_health_model.dart';
import 'package:flutter_skeleton/domain/model/technician_profile_model.dart';
import 'package:flutter_skeleton/domain/model/technician_sync_flush_model.dart';
import 'package:flutter_skeleton/domain/model/technician_sync_status_model.dart';
import 'package:flutter_skeleton/domain/model/technician_today_routes_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_brief_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_complete_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_media_model.dart';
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
  Future<TechnicianProfilePhotoResModel> saveProfilePhoto({
    required String storageKey,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: api_constants.technicianProfilePhoto,
        data: <String, dynamic>{
          'storageKey': storageKey.trim(),
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return TechnicianProfilePhotoResModel.fromJson(data);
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

  @override
  Future<TechnicianSyncStatusResModel> getSyncStatus({
    required String deviceId,
  }) async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianSyncStatus,
        queryParams: <String, dynamic>{'deviceId': deviceId},
      ),
    );

    return TechnicianSyncStatusResModel.fromJson(data);
  }

  @override
  Future<TechnicianDevicesResModel> getDevices() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianDevices,
      ),
    );

    return TechnicianDevicesResModel.fromJson(data);
  }

  @override
  Future<TechnicianRegisterDeviceResModel> registerDevice({
    required String deviceId,
    required String platform,
    required String deviceModel,
    required String appVersion,
    String? pushToken,
    required bool isPrimaryForRoute,
    String? idempotencyKey,
  }) async {
    final payload = <String, dynamic>{
      'deviceId': deviceId,
      'platform': platform,
      'deviceModel': deviceModel,
      'appVersion': appVersion,
      'isPrimaryForRoute': isPrimaryForRoute,
      if (pushToken != null && pushToken.trim().isNotEmpty)
        'pushToken': pushToken.trim(),
    };
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianDevices,
        data: payload,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianRegisterDeviceResModel.fromJson(data);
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
  Future<CreatePoolEquipmentResModel> addPoolEquipment({
    required String poolId,
    required String equipmentType,
    String? manufacturer,
    String? model,
    String? serialNumber,
    String? installedDate,
    String? warrantyExpiresDate,
    String? dataPlatePhotoKey,
    String? idempotencyKey,
  }) async {
    final trimmedManufacturer = manufacturer?.trim();
    final trimmedModel = model?.trim();
    final trimmedSerial = serialNumber?.trim();
    final trimmedInstalled = installedDate?.trim();
    final trimmedWarranty = warrantyExpiresDate?.trim();
    final trimmedPhotoKey = dataPlatePhotoKey?.trim();

    final body = <String, dynamic>{
      'equipmentType': equipmentType.trim(),
      if (trimmedManufacturer != null && trimmedManufacturer.isNotEmpty)
        'manufacturer': trimmedManufacturer,
      if (trimmedModel != null && trimmedModel.isNotEmpty)
        'model': trimmedModel,
      if (trimmedSerial != null && trimmedSerial.isNotEmpty)
        'serialNumber': trimmedSerial,
      if (trimmedInstalled != null && trimmedInstalled.isNotEmpty)
        'installedDate': trimmedInstalled,
      if (trimmedWarranty != null && trimmedWarranty.isNotEmpty)
        'warrantyExpiresDate': trimmedWarranty,
      if (trimmedPhotoKey != null && trimmedPhotoKey.isNotEmpty)
        'dataPlatePhotoKey': trimmedPhotoKey,
    };

    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianPools}/$poolId/equipment',
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return CreatePoolEquipmentResModel.fromJson(data);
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
  Future<TechnicianUploadUrlResModel> getTechnicianUploadUrl({
    required String purpose,
    required String mimeType,
    required String clientUuid,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: api_constants.technicianUploads,
        data: <String, dynamic>{
          'purpose': purpose,
          'mimeType': mimeType,
          'clientUuid': clientUuid,
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianUploadUrlResModel.fromJson(data);
  }

  Future<Response<dynamic>> _putBytesToSignedUrl({
    required String uploadUrl,
    required List<int> bytes,
    required Map<String, String> headers,
    String? fallbackContentType = 'image/jpeg',
  }) async {
    final connectivity = await Connectivity().checkConnectivity();
    if (!connectivity.any((r) => r != ConnectivityResult.none)) {
      throw const ApiException('Internet not connected');
    }

    final rawDio = Dio(
      BaseOptions(
        connectTimeout: const Duration(milliseconds: 120000),
        receiveTimeout: const Duration(milliseconds: 120000),
        sendTimeout: const Duration(milliseconds: 120000),
      ),
    );
    rawDio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: true),
    );

    final putHeaders = <String, dynamic>{
      ...headers,
      Headers.contentLengthHeader: bytes.length,
    };

    try {
      return await rawDio.putUri(
        Uri.parse(uploadUrl),
        data: Uint8List.fromList(bytes),
        options: Options(
          headers: putHeaders,
          contentType: headers['Content-Type'] ??
              headers['content-type'] ??
              fallbackContentType,
        ),
      );
    } on DioException catch (e) {
      throw ApiException(
        e.message?.isNotEmpty == true ? e.message! : 'Unable to upload media.',
        statusCode: e.response?.statusCode,
      );
    } on HttpException catch (e) {
      throw ApiException(e.message);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  @override
  Future<void> uploadFileToSignedUrl({
    required String uploadUrl,
    required List<int> bytes,
    required Map<String, String> headers,
  }) async {
    await _putBytesToSignedUrl(
      uploadUrl: uploadUrl,
      bytes: bytes,
      headers: headers,
      fallbackContentType: 'image/jpeg',
    );
  }

  @override
  Future<TechnicianEquipmentEventResModel> logEquipmentEvent({
    required String equipmentId,
    required String type,
    required String condition,
    Map<String, dynamic>? reading,
    String? note,
    String? photoKey,
    String? idempotencyKey,
  }) async {
    final trimmedNote = note?.trim();
    final trimmedPhotoKey = photoKey?.trim();
    final body = <String, dynamic>{
      'type': type,
      'condition': condition,
      if (reading != null) 'reading': reading,
      if (trimmedNote != null && trimmedNote.isNotEmpty) 'note': trimmedNote,
      if (trimmedPhotoKey != null && trimmedPhotoKey.isNotEmpty)
        'photoKey': trimmedPhotoKey,
    };
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianEquipment}/$equipmentId/events',
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianEquipmentEventResModel.fromJson(data);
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
  Future<CreateTechnicianCustomerResModel> createCustomer({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: api_constants.technicianCustomers,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return CreateTechnicianCustomerResModel.fromJson(data);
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

  @override
  Future<ShoppingListResModel> getShoppingList({String? stopId}) async {
    final trimmedStopId = stopId?.trim();
    final query = (trimmedStopId != null && trimmedStopId.isNotEmpty)
        ? <String, dynamic>{'stopId': trimmedStopId}
        : null;
    final data = await execute(
      apiCaller.get(
        url: api_constants.technicianShoppingList,
        queryParams: query,
      ),
    );
    return ShoppingListResModel.fromJson(data);
  }

  @override
  Future<ShoppingListItemActionResModel> updateShoppingListItemStatus({
    required String itemId,
    required String status,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.patch(
        url: '${api_constants.technicianShoppingList}/$itemId',
        data: <String, dynamic>{'status': status},
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return ShoppingListItemActionResModel.fromJson(data);
  }

  @override
  Future<CatalogItemsResModel> searchCatalogItems({String? search}) async {
    final trimmed = search?.trim();
    final query = (trimmed != null && trimmed.isNotEmpty)
        ? <String, dynamic>{'search': trimmed}
        : null;
    final data = await execute(
      apiCaller.get(
        url: api_constants.technicianCatalogItems,
        queryParams: query,
      ),
    );
    return CatalogItemsResModel.fromJson(data);
  }

  @override
  Future<ShoppingListItemActionResModel> addShoppingListItem({
    required String name,
    String? productId,
    required int quantity,
    required bool isBilled,
    String? stopId,
    String? idempotencyKey,
  }) async {
    final trimmedProductId = productId?.trim();
    final trimmedStopId = stopId?.trim();
    final body = <String, dynamic>{
      'name': name,
      if (trimmedProductId != null && trimmedProductId.isNotEmpty)
        'productId': trimmedProductId,
      'quantity': quantity,
      'isBilled': isBilled,
      if (trimmedStopId != null && trimmedStopId.isNotEmpty)
        'stopId': trimmedStopId,
    };
    final data = await execute(
      apiCaller.post(
        url: api_constants.technicianShoppingList,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return ShoppingListItemActionResModel.fromJson(data);
  }

  @override
  Future<CreateTechnicianWorkOrderResModel> createWorkOrder({
    required String customerId,
    required String workType,
    required String description,
    int? roughPriceInCents,
    required bool needsQuoteFirst,
    List<String>? photoKeys,
    String? idempotencyKey,
  }) async {
    final cleanedPhotoKeys = photoKeys
        ?.map((k) => k.trim())
        .where((k) => k.isNotEmpty)
        .toList();
    final body = <String, dynamic>{
      'customerId': customerId.trim(),
      'workType': workType.trim(),
      'description': description.trim(),
      if (roughPriceInCents != null) 'roughPriceInCents': roughPriceInCents,
      'needsQuoteFirst': needsQuoteFirst,
      if (cleanedPhotoKeys != null && cleanedPhotoKeys.isNotEmpty)
        'photoKeys': cleanedPhotoKeys,
    };
    final data = await execute(
      apiCaller.post(
        url: api_constants.technicianWorkOrders,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return CreateTechnicianWorkOrderResModel.fromJson(data);
  }

  @override
  Future<TechnicianWorkOrderDetailResModel> getWorkOrderDetail(
      String workOrderId) async {
    final data = await execute(
      apiCaller.get(
        url: '${api_constants.technicianWorkOrders}/${workOrderId.trim()}',
      ),
    );
    return TechnicianWorkOrderDetailResModel.fromJson(data);
  }

  @override
  Future<TechnicianWorkOrderPhotosResModel> addWorkOrderPhoto({
    required String workOrderId,
    required String storageKey,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url:
            '${api_constants.technicianWorkOrders}/${workOrderId.trim()}/photos',
        data: <String, dynamic>{
          'storageKey': storageKey.trim(),
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return TechnicianWorkOrderPhotosResModel.fromJson(data);
  }

  @override
  Future<TechnicianWorkOrderDetailResModel> toggleWorkOrderChecklistItem({
    required String workOrderId,
    required String itemId,
    required bool done,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url:
            '${api_constants.technicianWorkOrders}/${workOrderId.trim()}/checklist',
        data: <String, dynamic>{
          'itemId': itemId.trim(),
          'done': done,
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return TechnicianWorkOrderDetailResModel.fromJson(data);
  }

  @override
  Future<TechnicianWorkOrderDetailResModel> completeWorkOrder({
    required String workOrderId,
    String? note,
    String? idempotencyKey,
  }) async {
    final trimmedNote = note?.trim() ?? '';
    final data = await execute(
      apiCaller.post(
        url:
            '${api_constants.technicianWorkOrders}/${workOrderId.trim()}/complete',
        data: <String, dynamic>{
          if (trimmedNote.isNotEmpty) 'note': trimmedNote,
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return TechnicianWorkOrderDetailResModel.fromJson(data);
  }

  @override
  Future<VisitMediaListResModel> getVisitMedia(String visitId) async {
    final data = await execute(
      apiCaller.get(
        url: '${api_constants.technicianVisits}/$visitId/media',
      ),
    );
    return VisitMediaListResModel.fromJson(data);
  }

  @override
  Future<MediaUploadUrlResModel> getMediaUploadUrl({
    required String visitId,
    required String clientUuid,
    required String mimeType,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: api_constants.technicianMediaUploadUrl,
        data: <String, dynamic>{
          'visitId': visitId.trim(),
          'clientUuid': clientUuid.trim(),
          'mimeType': mimeType.trim(),
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return MediaUploadUrlResModel.fromJson(data);
  }

  @override
  Future<String?> uploadMediaBytesToSignedUrl({
    required String uploadUrl,
    required List<int> bytes,
    required String contentType,
  }) async {
    final trimmedType = contentType.trim();
    final response = await _putBytesToSignedUrl(
      uploadUrl: uploadUrl,
      bytes: bytes,
      headers: trimmedType.isNotEmpty
          ? <String, String>{'Content-Type': trimmedType}
          : const <String, String>{},
      fallbackContentType: trimmedType.isNotEmpty ? trimmedType : null,
    );
    final rawEtag =
        response.headers.value('etag') ?? response.headers.value('ETag');
    final cleaned = rawEtag?.replaceAll('"', '').trim();
    return (cleaned != null && cleaned.isNotEmpty) ? cleaned : null;
  }

  @override
  Future<VisitMediaConfirmResModel> confirmVisitMedia({
    required String visitId,
    required String storageKey,
    required String mimeType,
    required String checksumSha256,
    required String clientUuid,
    required String subject,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianVisits}/$visitId/media',
        data: <String, dynamic>{
          'storageKey': storageKey.trim(),
          'mimeType': mimeType.trim(),
          'checksumSha256': checksumSha256.trim(),
          'clientUuid': clientUuid.trim(),
          'subject': subject.trim(),
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return VisitMediaConfirmResModel.fromJson(data);
  }

  @override
  Future<MultipartInitiateResModel> initiateMultipartMediaUpload({
    required String visitId,
    required String clientUuid,
    required int durationSeconds,
    required int estimatedBytes,
    required String mimeType,
    required String subject,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianMediaMultipart}/initiate',
        data: <String, dynamic>{
          'visitId': visitId.trim(),
          'clientUuid': clientUuid.trim(),
          'durationSeconds': durationSeconds,
          'estimatedBytes': estimatedBytes,
          'mimeType': mimeType.trim(),
          'subject': subject.trim(),
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return MultipartInitiateResModel.fromJson(data);
  }

  @override
  Future<MultipartPartUrlResModel> getMultipartPartUrl({
    required String uploadId,
    required int partNumber,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianMediaMultipart}/$uploadId/part-url',
        data: <String, dynamic>{'partNumber': partNumber},
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return MultipartPartUrlResModel.fromJson(data);
  }

  @override
  Future<VisitMediaConfirmResModel> completeMultipartMediaUpload({
    required String uploadId,
    required List<Map<String, dynamic>> parts,
    required String checksumSha256,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianMediaMultipart}/$uploadId/complete',
        data: <String, dynamic>{
          'parts': parts,
          'checksumSha256': checksumSha256.trim(),
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return VisitMediaConfirmResModel.fromJson(data);
  }

  @override
  Future<MultipartAbortResModel> abortMultipartMediaUpload({
    required String uploadId,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianMediaMultipart}/$uploadId/abort',
        data: const <String, dynamic>{},
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return MultipartAbortResModel.fromJson(data);
  }

  @override
  Future<CompleteVisitResModel> completeVisit({
    required String visitId,
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) async {
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianVisits}/$visitId/complete',
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return CompleteVisitResModel.fromJson(data);
  }

  @override
  Future<VisitReportEmailSendResModel> emailVisitReport({
    required String visitId,
    List<String>? to,
    String? idempotencyKey,
  }) async {
    final cleanedTo = to
        ?.map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(5)
        .toList();
    final body = (cleanedTo != null && cleanedTo.isNotEmpty)
        ? <String, dynamic>{'to': cleanedTo}
        : const <String, dynamic>{};
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianVisits}/$visitId/report/email',
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return VisitReportEmailSendResModel.fromJson(data);
  }

  @override
  Future<TechnicianHelpResModel> getHelpSupport() async {
    final data = await execute(
      apiCaller.get(
        url: api_constants.technicianHelp,
      ),
    );
    return TechnicianHelpResModel.fromJson(data);
  }

  @override
  Future<TechnicianProblemReportResModel> reportProblem({
    required String description,
    required String appVersion,
    required String platform,
    Map<String, dynamic>? syncSnapshot,
    String? idempotencyKey,
  }) async {
    final body = <String, dynamic>{
      'description': description.trim(),
      'appVersion': appVersion.trim(),
      'platform': platform.trim(),
      if (syncSnapshot != null) 'syncSnapshot': syncSnapshot,
    };
    final data = await execute(
      apiCaller.post(
        url: api_constants.technicianProblemReports,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );
    return TechnicianProblemReportResModel.fromJson(data);
  }

  @override
  Future<LegalDocumentsResModel> getLegalDocuments() async {
    final data = await execute(
      apiCaller.get(
        url: api_constants.legalDocuments,
      ),
    );
    return LegalDocumentsResModel.fromJson(data);
  }

  @override
  Future<LegalDocumentDetailResModel> getLegalDocumentDetail(
    String idOrType,
  ) async {
    final encoded = Uri.encodeComponent(idOrType.trim());
    final data = await execute(
      apiCaller.get(
        url: '${api_constants.legalDocuments}/$encoded',
      ),
    );
    return LegalDocumentDetailResModel.fromJson(data);
  }
}

