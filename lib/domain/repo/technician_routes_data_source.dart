import '../model/countries_model.dart';
import '../model/legal_documents_model.dart';
import '../model/location_lookup_model.dart';
import '../model/technician_roles_model.dart';
import '../model/technician_shopping_list_model.dart';
import '../model/technician_badges_model.dart';
import '../model/technician_current_shift_model.dart';
import '../model/technician_customer_detail_model.dart';
import '../model/technician_customer_visits_model.dart';
import '../model/technician_visit_report_model.dart';
import '../model/technician_customers_model.dart';
import '../model/technician_end_of_day_model.dart';
import '../model/technician_equipment_detail_model.dart';
import '../model/technician_help_model.dart';
import '../model/technician_location_model.dart';
import '../model/technician_notifications_model.dart';
import '../model/technician_on_my_way_model.dart';
import '../model/technician_optimize_route_model.dart';
import '../model/technician_pool_equipment_model.dart';
import '../model/technician_pool_health_model.dart';
import '../model/technician_profile_model.dart';
import '../model/technician_sync_flush_model.dart';
import '../model/technician_sync_status_model.dart';
import '../model/technician_today_routes_model.dart';
import '../model/technician_visit_brief_model.dart';
import '../model/technician_visit_complete_model.dart';
import '../model/technician_visit_detail_model.dart';
import '../model/technician_visit_media_model.dart';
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
  Future<TechnicianProfilePhotoResModel> saveProfilePhoto({
    required String storageKey,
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
  Future<TechnicianSyncStatusResModel> getSyncStatus({
    required String deviceId,
  });
  Future<TechnicianDevicesResModel> getDevices();
  Future<TechnicianRegisterDeviceResModel> registerDevice({
    required String deviceId,
    required String platform,
    required String deviceModel,
    required String appVersion,
    String? pushToken,
    required bool isPrimaryForRoute,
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
  });
  Future<TechnicianEquipmentDetailResModel> getEquipmentDetail(
      String equipmentId);
  Future<TechnicianUploadUrlResModel> getTechnicianUploadUrl({
    required String purpose,
    required String mimeType,
    required String clientUuid,
    String? idempotencyKey,
  });
  Future<void> uploadFileToSignedUrl({
    required String uploadUrl,
    required List<int> bytes,
    required Map<String, String> headers,
  });
  Future<TechnicianEquipmentEventResModel> logEquipmentEvent({
    required String equipmentId,
    required String type,
    required String condition,
    Map<String, dynamic>? reading,
    String? note,
    String? photoKey,
    String? idempotencyKey,
  });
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
  Future<CreateTechnicianCustomerResModel> createCustomer({
    required Map<String, dynamic> body,
    String? idempotencyKey,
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
  Future<ShoppingListResModel> getShoppingList({String? stopId});
  Future<ShoppingListItemActionResModel> updateShoppingListItemStatus({
    required String itemId,
    required String status,
    String? idempotencyKey,
  });
  Future<CatalogItemsResModel> searchCatalogItems({String? search});
  Future<ShoppingListItemActionResModel> addShoppingListItem({
    required String name,
    String? productId,
    required int quantity,
    required bool isBilled,
    String? stopId,
    String? idempotencyKey,
  });
  Future<CreateTechnicianWorkOrderResModel> createWorkOrder({
    required String customerId,
    required String workType,
    required String description,
    int? roughPriceInCents,
    required bool needsQuoteFirst,
    List<String>? photoKeys,
    String? idempotencyKey,
  });
  Future<TechnicianWorkOrderDetailResModel> getWorkOrderDetail(
      String workOrderId);
  Future<TechnicianWorkOrderPhotosResModel> addWorkOrderPhoto({
    required String workOrderId,
    required String storageKey,
    String? idempotencyKey,
  });
  Future<TechnicianWorkOrderDetailResModel> toggleWorkOrderChecklistItem({
    required String workOrderId,
    required String itemId,
    required bool done,
    String? idempotencyKey,
  });
  Future<TechnicianWorkOrderDetailResModel> completeWorkOrder({
    required String workOrderId,
    String? note,
    String? idempotencyKey,
  });

  Future<VisitMediaListResModel> getVisitMedia(String visitId);

  Future<MediaUploadUrlResModel> getMediaUploadUrl({
    required String visitId,
    required String clientUuid,
    required String mimeType,
    String? idempotencyKey,
  });

  Future<String?> uploadMediaBytesToSignedUrl({
    required String uploadUrl,
    required List<int> bytes,
    required String contentType,
  });

  Future<VisitMediaConfirmResModel> confirmVisitMedia({
    required String visitId,
    required String storageKey,
    required String mimeType,
    required String checksumSha256,
    required String clientUuid,
    required String subject,
    String? idempotencyKey,
  });

  Future<MultipartInitiateResModel> initiateMultipartMediaUpload({
    required String visitId,
    required String clientUuid,
    required int durationSeconds,
    required int estimatedBytes,
    required String mimeType,
    required String subject,
    String? idempotencyKey,
  });

  Future<MultipartPartUrlResModel> getMultipartPartUrl({
    required String uploadId,
    required int partNumber,
    String? idempotencyKey,
  });

  Future<VisitMediaConfirmResModel> completeMultipartMediaUpload({
    required String uploadId,
    required List<Map<String, dynamic>> parts,
    required String checksumSha256,
    String? idempotencyKey,
  });

  Future<MultipartAbortResModel> abortMultipartMediaUpload({
    required String uploadId,
    String? idempotencyKey,
  });

  Future<CompleteVisitResModel> completeVisit({
    required String visitId,
    required Map<String, dynamic> body,
    String? idempotencyKey,
  });

  Future<VisitReportEmailSendResModel> emailVisitReport({
    required String visitId,
    List<String>? to,
    String? idempotencyKey,
  });

  Future<TechnicianHelpResModel> getHelpSupport();

  Future<TechnicianProblemReportResModel> reportProblem({
    required String description,
    required String appVersion,
    required String platform,
    Map<String, dynamic>? syncSnapshot,
    String? idempotencyKey,
  });

  Future<LegalDocumentsResModel> getLegalDocuments();

  Future<LegalDocumentDetailResModel> getLegalDocumentDetail(String idOrType);
}

