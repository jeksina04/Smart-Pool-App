const String baseUrl = "http://176.57.189.222";

// Endpoints
const String login = "/api/mob/login";
const String loginApi = login;

const String sendOtp = "/api/mob/otp/send";
const String verifyOtp = "/api/mob/otp/verify";
const String register = "/api/mob/register";
const String resetPassword = "/api/mob/reset-password";
const String appConfig = "/api/mob/app-config";
const String technicianTodayRoutes = "/api/mob/technician/routes/today";
const String technicianBadges = "/api/mob/technician/badges";
const String technicianCurrentShift = "/api/mob/technician/shifts/current";
const String technicianClockIn = "/api/mob/technician/shifts/clock-in";
const String technicianClockOut = "/api/mob/technician/shifts/clock-out";
const String technicianEndOfDay = "/api/mob/technician/shifts/end-of-day";
const String technicianBreak = "/api/mob/technician/shifts/break";
const String technicianSyncFlush = "/api/mob/technician/sync/flush";
const String technicianSyncStatus = "/api/mob/technician/sync/status";
const String technicianDevices = "/api/mob/technician/devices";
const String technicianLocation = "/api/mob/technician/location";
const String technicianRoutes = "/api/mob/technician/routes";
const String technicianVisits = "/api/mob/technician/visits";
const String technicianPools = "/api/mob/technician/pools";
const String technicianEquipment = "/api/mob/technician/equipment";
const String technicianProfile = "/api/mob/technician/profile";
const String technicianNotifications = "/api/mob/technician/notifications";
const String technicianNotificationsRead =
    "/api/mob/technician/notifications/read";
const String technicianWorkOrders = "/api/mob/technician/work-orders";
const String technicianToolsLsi = "/api/mob/technician/tools/lsi";
const String technicianCustomers = "/api/mob/technician/customers";
const String technicianRoles = "/api/mob/technician/roles";
const String technicianShoppingList = "/api/mob/technician/shopping-list";
const String technicianCatalogItems = "/api/mob/technician/catalog-items";
const String technicianUploads = "/api/mob/technician/uploads";
const String technicianMediaUploadUrl = "/api/mob/technician/media/upload-url";
const String technicianMediaMultipart = "/api/mob/technician/media/multipart";
const String countries = "/api/mob/countries";
const String zipcodeLookup = "/api/mob/zipcode";
const String states = "/api/mob/states";
const String cities = "/api/mob/cities";
const String logout = "/api/mob/logout";

// Request codes
const int loginApiReq = 1;
const int sendOtpReq = 2;
const int verifyOtpReq = 3;
const int registerReq = 4;
const int resetPasswordReq = 5;
const int appConfigReq = 6;
const int technicianTodayRoutesReq = 7;
const int technicianBadgesReq = 8;
const int technicianCurrentShiftReq = 9;
const int technicianRouteOptimizeReq = 10;
const int technicianRouteOrderReq = 11;
const int technicianClockInReq = 12;
const int technicianLocationReq = 13;
const int technicianBreakReq = 14;
const int technicianEndOfDayReq = 15;
const int technicianClockOutReq = 16;
const int technicianSyncFlushReq = 17;
const int technicianVisitDetailReq = 18;
const int technicianVisitOnMyWayReq = 19;
const int technicianPoolEquipmentReq = 20;
const int technicianEquipmentDetailReq = 21;
const int technicianPoolHealthReq = 22;
const int technicianVisitBriefReq = 23;
const int technicianVisitStartReq = 24;
const int technicianProfileReq = 25;
const int logoutReq = 26;
const int technicianNotificationsReq = 27;
const int technicianNotificationsReadReq = 28;
const int technicianWorkOrdersReq = 29;
const int technicianVisitPatchReq = 30;
const int technicianToolsLsiReq = 31;
const int technicianVisitDosageReq = 32;
const int technicianCustomersReq = 33;
const int technicianCustomerDetailReq = 34;
const int technicianCustomerVisitsReq = 35;
const int technicianVisitReportReq = 36;
const int countriesReq = 37;
const int zipcodeLookupReq = 38;
const int statesReq = 39;
const int citiesReq = 40;
const int technicianProfilePatchReq = 41;
const int technicianRolesReq = 42;
const int technicianShoppingListReq = 43;
const int technicianCatalogItemsReq = 44;
const int technicianUploadsReq = 45;
const int technicianEquipmentEventReq = 46;



