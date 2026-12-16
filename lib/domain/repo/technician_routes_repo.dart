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

  Future<TechnicianProfilePhotoResModel> saveProfilePhoto({
    required String storageKey,
    String? idempotencyKey,
  }) {
    return dataSource.saveProfilePhoto(
      storageKey: storageKey,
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

  Future<TechnicianSyncStatusResModel> getSyncStatus({
    required String deviceId,
  }) {
    return dataSource.getSyncStatus(deviceId: deviceId);
  }

  Future<TechnicianDevicesResModel> getDevices() {
    return dataSource.getDevices();
  }

  Future<TechnicianRegisterDeviceResModel> registerDevice({
    required String deviceId,
    required String platform,
    required String deviceModel,
    required String appVersion,
    String? pushToken,
    required bool isPrimaryForRoute,
    String? idempotencyKey,
  }) {
    return dataSource.registerDevice(
      deviceId: deviceId,
      platform: platform,
      deviceModel: deviceModel,
      appVersion: appVersion,
      pushToken: pushToken,
      isPrimaryForRoute: isPrimaryForRoute,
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
  }) {
    return dataSource.addPoolEquipment(
      poolId: poolId,
      equipmentType: equipmentType,
      manufacturer: manufacturer,
      model: model,
      serialNumber: serialNumber,
      installedDate: installedDate,
      warrantyExpiresDate: warrantyExpiresDate,
      dataPlatePhotoKey: dataPlatePhotoKey,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianEquipmentDetailResModel> getEquipmentDetail(
      String equipmentId) {
    return dataSource.getEquipmentDetail(equipmentId);
  }

  Future<TechnicianUploadUrlResModel> getTechnicianUploadUrl({
    required String purpose,
    required String mimeType,
    required String clientUuid,
    String? idempotencyKey,
  }) {
    return dataSource.getTechnicianUploadUrl(
      purpose: purpose,
      mimeType: mimeType,
      clientUuid: clientUuid,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<void> uploadFileToSignedUrl({
    required String uploadUrl,
    required List<int> bytes,
    required Map<String, String> headers,
  }) {
    return dataSource.uploadFileToSignedUrl(
      uploadUrl: uploadUrl,
      bytes: bytes,
      headers: headers,
    );
  }

  Future<TechnicianEquipmentEventResModel> logEquipmentEvent({
    required String equipmentId,
    required String type,
    required String condition,
    Map<String, dynamic>? reading,
    String? note,
    String? photoKey,
    String? idempotencyKey,
  }) {
    return dataSource.logEquipmentEvent(
      equipmentId: equipmentId,
      type: type,
      condition: condition,
      reading: reading,
      note: note,
      photoKey: photoKey,
      idempotencyKey: idempotencyKey,
    );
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

  Future<CreateTechnicianCustomerResModel> createCustomer({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) {
    return dataSource.createCustomer(
      body: body,
      idempotencyKey: idempotencyKey,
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

  Future<ShoppingListResModel> getShoppingList({String? stopId}) {
    return dataSource.getShoppingList(stopId: stopId);
  }

  Future<ShoppingListItemActionResModel> updateShoppingListItemStatus({
    required String itemId,
    required String status,
    String? idempotencyKey,
  }) {
    return dataSource.updateShoppingListItemStatus(
      itemId: itemId,
      status: status,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<CatalogItemsResModel> searchCatalogItems({String? search}) {
    return dataSource.searchCatalogItems(search: search);
  }

  Future<ShoppingListItemActionResModel> addShoppingListItem({
    required String name,
    String? productId,
    required int quantity,
    required bool isBilled,
    String? stopId,
    String? idempotencyKey,
  }) {
    return dataSource.addShoppingListItem(
      name: name,
      productId: productId,
      quantity: quantity,
      isBilled: isBilled,
      stopId: stopId,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<CreateTechnicianWorkOrderResModel> createWorkOrder({
    required String customerId,
    required String workType,
    required String description,
    int? roughPriceInCents,
    required bool needsQuoteFirst,
    List<String>? photoKeys,
    String? idempotencyKey,
  }) {
    return dataSource.createWorkOrder(
      customerId: customerId,
      workType: workType,
      description: description,
      roughPriceInCents: roughPriceInCents,
      needsQuoteFirst: needsQuoteFirst,
      photoKeys: photoKeys,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianWorkOrderDetailResModel> getWorkOrderDetail(
      String workOrderId) {
    return dataSource.getWorkOrderDetail(workOrderId);
  }

  Future<TechnicianWorkOrderPhotosResModel> addWorkOrderPhoto({
    required String workOrderId,
    required String storageKey,
    String? idempotencyKey,
  }) {
    return dataSource.addWorkOrderPhoto(
      workOrderId: workOrderId,
      storageKey: storageKey,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianWorkOrderDetailResModel> toggleWorkOrderChecklistItem({
    required String workOrderId,
    required String itemId,
    required bool done,
    String? idempotencyKey,
  }) {
    return dataSource.toggleWorkOrderChecklistItem(
      workOrderId: workOrderId,
      itemId: itemId,
      done: done,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianWorkOrderDetailResModel> completeWorkOrder({
    required String workOrderId,
    String? note,
    String? idempotencyKey,
  }) {
    return dataSource.completeWorkOrder(
      workOrderId: workOrderId,
      note: note,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<VisitMediaListResModel> getVisitMedia(String visitId) =>
      dataSource.getVisitMedia(visitId);

  Future<MediaUploadUrlResModel> getMediaUploadUrl({
    required String visitId,
    required String clientUuid,
    required String mimeType,
    String? idempotencyKey,
  }) {
    return dataSource.getMediaUploadUrl(
      visitId: visitId,
      clientUuid: clientUuid,
      mimeType: mimeType,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<String?> uploadMediaBytesToSignedUrl({
    required String uploadUrl,
    required List<int> bytes,
    required String contentType,
  }) {
    return dataSource.uploadMediaBytesToSignedUrl(
      uploadUrl: uploadUrl,
      bytes: bytes,
      contentType: contentType,
    );
  }

  Future<VisitMediaConfirmResModel> confirmVisitMedia({
    required String visitId,
    required String storageKey,
    required String mimeType,
    required String checksumSha256,
    required String clientUuid,
    required String subject,
    String? idempotencyKey,
  }) {
    return dataSource.confirmVisitMedia(
      visitId: visitId,
      storageKey: storageKey,
      mimeType: mimeType,
      checksumSha256: checksumSha256,
      clientUuid: clientUuid,
      subject: subject,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<MultipartInitiateResModel> initiateMultipartMediaUpload({
    required String visitId,
    required String clientUuid,
    required int durationSeconds,
    required int estimatedBytes,
    required String mimeType,
    required String subject,
    String? idempotencyKey,
  }) {
    return dataSource.initiateMultipartMediaUpload(
      visitId: visitId,
      clientUuid: clientUuid,
      durationSeconds: durationSeconds,
      estimatedBytes: estimatedBytes,
      mimeType: mimeType,
      subject: subject,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<MultipartPartUrlResModel> getMultipartPartUrl({
    required String uploadId,
    required int partNumber,
    String? idempotencyKey,
  }) {
    return dataSource.getMultipartPartUrl(
      uploadId: uploadId,
      partNumber: partNumber,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<VisitMediaConfirmResModel> completeMultipartMediaUpload({
    required String uploadId,
    required List<Map<String, dynamic>> parts,
    required String checksumSha256,
    String? idempotencyKey,
  }) {
    return dataSource.completeMultipartMediaUpload(
      uploadId: uploadId,
      parts: parts,
      checksumSha256: checksumSha256,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<MultipartAbortResModel> abortMultipartMediaUpload({
    required String uploadId,
    String? idempotencyKey,
  }) {
    return dataSource.abortMultipartMediaUpload(
      uploadId: uploadId,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<CompleteVisitResModel> completeVisit({
    required String visitId,
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) {
    return dataSource.completeVisit(
      visitId: visitId,
      body: body,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<VisitReportEmailSendResModel> emailVisitReport({
    required String visitId,
    List<String>? to,
    String? idempotencyKey,
  }) {
    return dataSource.emailVisitReport(
      visitId: visitId,
      to: to,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianHelpResModel> getHelpSupport() {
    return dataSource.getHelpSupport();
  }

  Future<TechnicianProblemReportResModel> reportProblem({
    required String description,
    required String appVersion,
    required String platform,
    Map<String, dynamic>? syncSnapshot,
    String? idempotencyKey,
  }) {
    return dataSource.reportProblem(
      description: description,
      appVersion: appVersion,
      platform: platform,
      syncSnapshot: syncSnapshot,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<LegalDocumentsResModel> getLegalDocuments() {
    return dataSource.getLegalDocuments();
  }

  Future<LegalDocumentDetailResModel> getLegalDocumentDetail(String idOrType) {
    return dataSource.getLegalDocumentDetail(idOrType);
  }
}

