import 'app_config_interactor.dart';
import 'countries_interactor.dart';
import 'legal_documents_interactor.dart';
import 'location_lookup_interactor.dart';
import 'login_interactor.dart';
import 'logout_interactor.dart';
import 'otp_interactor.dart';
import 'register_interactor.dart';
import 'technician_badges_interactor.dart';
import 'technician_break_interactor.dart';
import 'technician_clock_in_interactor.dart';
import 'technician_clock_out_interactor.dart';
import 'technician_current_shift_interactor.dart';
import 'technician_customer_detail_interactor.dart';
import 'technician_customer_visits_interactor.dart';
import 'technician_visit_report_interactor.dart';
import 'technician_customers_interactor.dart';
import 'technician_end_of_day_interactor.dart';
import 'technician_equipment_detail_interactor.dart';
import 'technician_equipment_event_interactor.dart';
import 'technician_help_interactor.dart';
import 'technician_notifications_interactor.dart';
import 'technician_notifications_read_interactor.dart';
import 'technician_on_my_way_interactor.dart';
import 'technician_optimize_route_interactor.dart';
import 'technician_pool_equipment_interactor.dart';
import 'technician_pool_health_interactor.dart';
import 'technician_profile_interactor.dart';
import 'technician_roles_interactor.dart';
import 'technician_shopping_list_interactor.dart';
import 'technician_send_location_interactor.dart';
import 'technician_sync_flush_interactor.dart';
import 'technician_sync_status_interactor.dart';
import 'technician_today_routes_interactor.dart';
import 'technician_update_route_order_interactor.dart';
import 'technician_visit_brief_interactor.dart';
import 'technician_visit_complete_interactor.dart';
import 'technician_visit_detail_interactor.dart';
import 'technician_visit_dosage_interactor.dart';
import 'technician_visit_media_interactor.dart';
import 'technician_visit_patch_interactor.dart';
import 'technician_visit_start_interactor.dart';
import 'technician_water_lsi_interactor.dart';
import 'technician_work_orders_interactor.dart';

class Interactor {
  final Login login;
  final Logout logout;
  final SendOtp sendOtp;
  final VerifyOtp verifyOtp;
  final RegisterUser register;
  final ResetPassword resetPassword;
  final GetAppConfig getAppConfig;
  final GetCountries getCountries;
  final LookupZipcode lookupZipcode;
  final GetStates getStates;
  final GetCities getCities;
  final GetTechnicianTodayRoutes getTechnicianTodayRoutes;
  final GetTechnicianBadges getTechnicianBadges;
  final GetTechnicianProfile getTechnicianProfile;
  final PatchTechnicianProfile patchTechnicianProfile;
  final SaveTechnicianProfilePhoto saveTechnicianProfilePhoto;
  final GetTechnicianRoles getTechnicianRoles;
  final GetTechnicianShoppingList getTechnicianShoppingList;
  final UpdateShoppingListItemStatus updateShoppingListItemStatus;
  final SearchCatalogItems searchCatalogItems;
  final AddShoppingListItem addShoppingListItem;
  final GetTechnicianNotifications getTechnicianNotifications;
  final MarkAllTechnicianNotificationsRead markAllTechnicianNotificationsRead;
  final GetTechnicianWorkOrders getTechnicianWorkOrders;
  final CreateTechnicianWorkOrder createTechnicianWorkOrder;
  final GetTechnicianWorkOrderDetail getTechnicianWorkOrderDetail;
  final AddTechnicianWorkOrderPhoto addTechnicianWorkOrderPhoto;
  final ToggleTechnicianWorkOrderChecklist toggleTechnicianWorkOrderChecklist;
  final CompleteTechnicianWorkOrder completeTechnicianWorkOrder;
  final GetTechnicianCustomers getTechnicianCustomers;
  final CreateTechnicianCustomer createTechnicianCustomer;
  final GetTechnicianCustomerDetail getTechnicianCustomerDetail;
  final GetTechnicianCustomerVisits getTechnicianCustomerVisits;
  final GetTechnicianVisitReport getTechnicianVisitReport;
  final GetTechnicianCurrentShift getTechnicianCurrentShift;
  final OptimizeTechnicianRoute optimizeTechnicianRoute;
  final UpdateTechnicianRouteOrder updateTechnicianRouteOrder;
  final ClockInTechnicianShift clockInTechnicianShift;
  final SendTechnicianLocation sendTechnicianLocation;
  final TechnicianShiftBreak technicianShiftBreak;
  final GetTechnicianEndOfDay getTechnicianEndOfDay;
  final ClockOutTechnicianShift clockOutTechnicianShift;
  final FlushTechnicianSyncQueue flushTechnicianSyncQueue;
  final GetTechnicianSyncStatus getTechnicianSyncStatus;
  final GetTechnicianDevices getTechnicianDevices;
  final RegisterTechnicianDevice registerTechnicianDevice;
  final GetTechnicianVisitDetail getTechnicianVisitDetail;
  final PatchTechnicianVisit patchTechnicianVisit;
  final CalculateWaterLsi calculateWaterLsi;
  final GetTechnicianDosageRecommendation getTechnicianDosageRecommendation;
  final SendTechnicianOnMyWay sendTechnicianOnMyWay;
  final GetTechnicianPoolEquipment getTechnicianPoolEquipment;
  final AddTechnicianPoolEquipment addTechnicianPoolEquipment;
  final GetTechnicianEquipmentDetail getTechnicianEquipmentDetail;
  final GetTechnicianUploadUrl getTechnicianUploadUrl;
  final UploadFileToSignedUrl uploadFileToSignedUrl;
  final LogTechnicianEquipmentEvent logTechnicianEquipmentEvent;
  final GetTechnicianPoolHealth getTechnicianPoolHealth;
  final GetTechnicianVisitBrief getTechnicianVisitBrief;
  final StartTechnicianVisit startTechnicianVisit;
  final GetTechnicianVisitMedia getTechnicianVisitMedia;
  final GetTechnicianMediaUploadUrl getTechnicianMediaUploadUrl;
  final UploadMediaBytesToSignedUrl uploadMediaBytesToSignedUrl;
  final ConfirmTechnicianVisitMedia confirmTechnicianVisitMedia;
  final InitiateTechnicianMultipartMediaUpload
      initiateTechnicianMultipartMediaUpload;
  final GetTechnicianMultipartPartUrl getTechnicianMultipartPartUrl;
  final CompleteTechnicianMultipartMediaUpload
      completeMultipartMediaUpload;
  final AbortTechnicianMultipartMediaUpload abortTechnicianMultipartMediaUpload;
  final CompleteTechnicianVisit completeTechnicianVisit;
  final EmailTechnicianVisitReport emailTechnicianVisitReport;
  final GetTechnicianHelp getTechnicianHelp;
  final ReportTechnicianProblem reportTechnicianProblem;
  final GetLegalDocuments getLegalDocuments;
  final GetLegalDocumentDetail getLegalDocumentDetail;

  Interactor(
    this.login, {
    required this.logout,
    required this.sendOtp,
    required this.verifyOtp,
    required this.register,
    required this.resetPassword,
    required this.getAppConfig,
    required this.getCountries,
    required this.lookupZipcode,
    required this.getStates,
    required this.getCities,
    required this.getTechnicianTodayRoutes,
    required this.getTechnicianBadges,
    required this.getTechnicianProfile,
    required this.patchTechnicianProfile,
    required this.saveTechnicianProfilePhoto,
    required this.getTechnicianRoles,
    required this.getTechnicianShoppingList,
    required this.updateShoppingListItemStatus,
    required this.searchCatalogItems,
    required this.addShoppingListItem,
    required this.getTechnicianNotifications,
    required this.markAllTechnicianNotificationsRead,
    required this.getTechnicianWorkOrders,
    required this.createTechnicianWorkOrder,
    required this.getTechnicianWorkOrderDetail,
    required this.addTechnicianWorkOrderPhoto,
    required this.toggleTechnicianWorkOrderChecklist,
    required this.completeTechnicianWorkOrder,
    required this.getTechnicianCustomers,
    required this.createTechnicianCustomer,
    required this.getTechnicianCustomerDetail,
    required this.getTechnicianCustomerVisits,
    required this.getTechnicianVisitReport,
    required this.getTechnicianCurrentShift,
    required this.optimizeTechnicianRoute,
    required this.updateTechnicianRouteOrder,
    required this.clockInTechnicianShift,
    required this.sendTechnicianLocation,
    required this.technicianShiftBreak,
    required this.getTechnicianEndOfDay,
    required this.clockOutTechnicianShift,
    required this.flushTechnicianSyncQueue,
    required this.getTechnicianSyncStatus,
    required this.getTechnicianDevices,
    required this.registerTechnicianDevice,
    required this.getTechnicianVisitDetail,
    required this.patchTechnicianVisit,
    required this.calculateWaterLsi,
    required this.getTechnicianDosageRecommendation,
    required this.sendTechnicianOnMyWay,
    required this.getTechnicianPoolEquipment,
    required this.addTechnicianPoolEquipment,
    required this.getTechnicianEquipmentDetail,
    required this.getTechnicianUploadUrl,
    required this.uploadFileToSignedUrl,
    required this.logTechnicianEquipmentEvent,
    required this.getTechnicianPoolHealth,
    required this.getTechnicianVisitBrief,
    required this.startTechnicianVisit,
    required this.getTechnicianVisitMedia,
    required this.getTechnicianMediaUploadUrl,
    required this.uploadMediaBytesToSignedUrl,
    required this.confirmTechnicianVisitMedia,
    required this.initiateTechnicianMultipartMediaUpload,
    required this.getTechnicianMultipartPartUrl,
    required this.completeMultipartMediaUpload,
    required this.abortTechnicianMultipartMediaUpload,
    required this.completeTechnicianVisit,
    required this.emailTechnicianVisitReport,
    required this.getTechnicianHelp,
    required this.reportTechnicianProblem,
    required this.getLegalDocuments,
    required this.getLegalDocumentDetail,
  });
}

