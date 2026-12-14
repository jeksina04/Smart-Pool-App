import 'customer_interactor/customer_interactor.dart';
import 'login_interactor.dart';
import 'otp_interactor.dart';
import 'register_interactor.dart';

class Interactor {
  final Login login;
  final SendOtp sendOtp;
  final VerifyOtp verifyOtp;
  final RegisterUser register;
  final ResetPassword resetPassword;
  /*final GetCustomerHome getCustomerHome;
  final GetNotifications getNotifications;
  final GetCustomerCompanies getCustomerCompanies;
  final MarkNotificationsRead markNotificationsRead;
  final GetInvitations getInvitations;
  final AcceptInvitation acceptInvitation;
  final DeclineInvitation declineInvitation;
  final GetPoolHealth getPoolHealth;
  final GetWaterTestHistory getWaterTestHistory;
  final GetScheduledVisits getScheduledVisits;
  final MarkVisitUnavailable markVisitUnavailable;
  final MarkVisitAvailable markVisitAvailable;
  final GetUpcomingVisitDetail getUpcomingVisitDetail;
  final UpdateVisitNote updateVisitNote;
  final CreateServiceRequest createServiceRequest;
  final GetServiceRequestOptions getServiceRequestOptions;
  final GetPhotoUploadUrl getPhotoUploadUrl;
  final UploadPhotoBytes uploadPhotoBytes;
  final GetAddOns getAddOns;
  final GetAddOnDetail getAddOnDetail;
  final QuoteAddOn quoteAddOn;
  final CreateAddOnOrder createAddOnOrder;
  final CancelAddOnOrder cancelAddOnOrder;
  final GetQuotes getQuotes;
  final ApproveQuote approveQuote;
  final DeclineQuote declineQuote;
  final GetCustomerHistory getCustomerHistory;
  final GetVisitDetail getVisitDetail;
  final RateVisit rateVisit;
  final GetCustomerProfile getCustomerProfile;
  final GetCustomerPlan getCustomerPlan;
  final GetCustomerInvoices getCustomerInvoices;
  final LogoutUser logoutUser;
  final GetServiceStatus getServiceStatus;
  final GetCustomerLicence getCustomerLicence;
  final GetTechnicianProfile getTechnicianProfile;
  final GetSupportReportOptions getSupportReportOptions;
  final CreateSupportReport createSupportReport;
  final SwitchCompany switchCompany;
  final GetSupportMessages getSupportMessages;
  final GetSupportSocketAuth getSupportSocketAuth;
  final GetChatPhotoUploadUrl getChatPhotoUploadUrl;
  final SendSupportMessage sendSupportMessage;
  final MarkSupportRead markSupportRead;
  final GetCustomerPools getCustomerPools;*/

  Interactor(
    this.login, {
    required this.sendOtp,
    required this.verifyOtp,
    required this.register,
    required this.resetPassword,
    /*required this.getCustomerHome,
    required this.getNotifications,
    required this.getCustomerCompanies,
    required this.markNotificationsRead,
    required this.getInvitations,
    required this.acceptInvitation,
    required this.declineInvitation,
    required this.getPoolHealth,
    required this.getWaterTestHistory,
    required this.getScheduledVisits,
    required this.markVisitUnavailable,
    required this.markVisitAvailable,
    required this.getUpcomingVisitDetail,
    required this.updateVisitNote,
    required this.createServiceRequest,
    required this.getServiceRequestOptions,
    required this.getPhotoUploadUrl,
    required this.uploadPhotoBytes,
    required this.getAddOns,
    required this.getAddOnDetail,
    required this.quoteAddOn,
    required this.createAddOnOrder,
    required this.cancelAddOnOrder,
    required this.getQuotes,
    required this.approveQuote,
    required this.declineQuote,
    required this.getCustomerHistory,
    required this.getVisitDetail,
    required this.rateVisit,
    required this.getCustomerProfile,
    required this.getCustomerPlan,
    required this.getCustomerInvoices,
    required this.logoutUser,
    required this.getServiceStatus,
    required this.getCustomerLicence,
    required this.getTechnicianProfile,
    required this.getSupportReportOptions,
    required this.createSupportReport,
    required this.switchCompany,
    required this.getSupportMessages,
    required this.getSupportSocketAuth,
    required this.getChatPhotoUploadUrl,
    required this.sendSupportMessage,
    required this.markSupportRead,
    required this.getCustomerPools,*/
  });
}
