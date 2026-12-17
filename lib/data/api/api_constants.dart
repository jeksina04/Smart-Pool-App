const String baseUrl = "http://176.57.189.222";

// Endpoints
const String login = "/api/mob/login";
const String loginApi = login;

const String sendOtp = "/api/mob/otp/send";
const String verifyOtp = "/api/mob/otp/verify";
const String register = "/api/mob/register";
const String resetPassword = "/api/mob/reset-password";

// Customer Endpoints
const String customerHome = "/api/mob/customer/home";
const String customerNotifications = "/api/mob/customer/notifications";
const String customerCompanies = "/api/mob/customer/companies";
const String customerNotificationsRead = "/api/mob/customer/notifications/read";
const String customerInvitations = "/api/mob/customer/invitations";
const String customerAcceptInvitation = "/api/mob/customer/invitations";
const String customerDeclineInvitation = "/api/mob/customer/invitations";
const String customerPoolHealth = "/api/mob/customer/pool-health";
const String customerReadingsHistory = "/api/mob/customer/readings/history";
const String customerScheduledVisits = "/api/mob/customer/scheduled-visits";
const String customerVisitsBase = "/api/mob/customer/visits";
const String customerUpcomingVisit = "/api/mob/customer/scheduled-visits";
const String customerServiceRequests = "/api/mob/customer/service-requests";
const String customerAddOns = "/api/mob/customer/add-ons";
const String customerAddOnOrders = "/api/mob/customer/add-on-orders";
const String customerQuotes = "/api/mob/customer/quotes";
const String customerHistory = "/api/mob/customer/history";
const String customerProfile = "/api/mob/customer/profile";
const String customerPlan = "/api/mob/customer/plan";
const String customerInvoices = "/api/mob/customer/invoices";
const String logout = "/api/mob/logout";
const String customerServiceStatus = "/api/mob/customer/service-status";
const String customerLicence = "/api/mob/customer/companies/licence";
const String customerTechnician = "/api/mob/customer/technicians";
const String customerSupportReports = "/api/mob/customer/support-reports";
const String customerSwitchCompany = "/api/mob/customer/switch-company";
const String customerSupportMessages = "/api/mob/customer/support/messages";
const String customerSupportSocketAuth = "/api/mob/customer/support/socket-auth";
const String customerSupportRead = "/api/mob/customer/support/read";
const String customerPools = "/api/mob/customer/pools";
const String customerPaymentMethods = "/api/mob/customer/payment-methods";
const String customerLegalDocuments = "/api/mob/legal/documents";
const String customerHelp = "/api/mob/customer/help";
const String customerNotificationPreferences = "/api/mob/customer/notification-preferences";
const String customerReportEmails = "/api/mob/customer/report-emails";
const String customerProfilePhone = "/api/mob/customer/profile/phone";
const String customerProfileEmail = "/api/mob/customer/profile/email";
const String customerProfilePhoto = "/api/mob/customer/profile/photo";
const String customerUploads = "/api/mob/customer/uploads";
const String customerAccount = "/api/mob/customer/account";

// Request codes
const int loginApiReq = 1;
const int sendOtpReq = 2;
const int verifyOtpReq = 3;
const int registerReq = 4;
const int resetPasswordReq = 5;
