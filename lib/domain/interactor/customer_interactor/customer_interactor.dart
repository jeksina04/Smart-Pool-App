/*import '../../../core/error/result.dart';

import '../../model/customer_model/add_on_checkout_model.dart';
import '../../model/customer_model/add_ons_model.dart';
import '../../model/customer_model/customer_history_model.dart';
import '../../model/customer_model/customer_home_model.dart';
import '../../model/customer_model/customer_invoices_model.dart';
import '../../model/customer_model/customer_licence_model.dart';
import '../../model/customer_model/customer_notification_model.dart';
import '../../model/customer_model/customer_company_model.dart';
import '../../model/customer_model/customer_plan_model.dart';
import '../../model/customer_model/customer_pools_model.dart';
import '../../model/customer_model/customer_profile_model.dart';
import '../../model/customer_model/logout_model.dart';
import '../../model/customer_model/pool_health_model.dart';
import '../../model/customer_model/quote_model.dart';
import '../../model/customer_model/rate_visit_model.dart';
import '../../model/customer_model/scheduled_visits_model.dart';
import '../../model/customer_model/service_request_model.dart';
import '../../model/customer_model/service_status_model.dart';
import '../../model/customer_model/support_chat_model.dart';
import '../../model/customer_model/support_report_model.dart';
import '../../model/customer_model/switch_company_model.dart';
import '../../model/customer_model/technician_profile_model.dart';
import '../../model/customer_model/upcoming_visit_model.dart';
import '../../model/customer_model/visit_detail_model.dart';
import '../../model/customer_model/water_test_history_model.dart';

import '../../repo/customer_repo/customer_repo.dart';

class GetCustomerHome {
  final CustomerRepo _repo;
  GetCustomerHome(this._repo);

  Future<Result<CustomerHomeResModel>> invoke() =>
      _repo.getCustomerHome();
}

class GetNotifications {
  final CustomerRepo _repo;
  GetNotifications(this._repo);

  Future<Result<NotificationResModel>> invoke({int limit = 50}) =>
      _repo.getNotifications(limit: limit);
}

class GetCustomerCompanies {
  final CustomerRepo _repo;
  GetCustomerCompanies(this._repo);

  Future<Result<CustomerCompanyResModel>> invoke() =>
      _repo.getCustomerCompanies();
}

class MarkNotificationsRead {
  final CustomerRepo _repo;
  MarkNotificationsRead(this._repo);

  Future<Result<void>> invoke() =>
      _repo.markNotificationsRead();
}

class GetInvitations {
  final CustomerRepo _repo;
  GetInvitations(this._repo);

  Future<Result<Map<String, dynamic>>> invoke() =>
      _repo.getInvitations();
}

class AcceptInvitation {
  final CustomerRepo _repo;
  AcceptInvitation(this._repo);

  Future<Result<Map<String, dynamic>>> invoke({
    required String id,
  }) =>
      _repo.acceptInvitation(id: id);
}

class DeclineInvitation {
  final CustomerRepo _repo;
  DeclineInvitation(this._repo);

  Future<Result<Map<String, dynamic>>> invoke({
    required String id,
  }) =>
      _repo.declineInvitation(id: id);
}

class GetPoolHealth {
  final CustomerRepo _repo;
  GetPoolHealth(this._repo);

  Future<Result<PoolHealthResModel>> invoke() =>
      _repo.getPoolHealth();
}

class GetWaterTestHistory {
  final CustomerRepo _repo;
  GetWaterTestHistory(this._repo);

  Future<Result<WaterTestHistoryResModel>> invoke({
    int weeks = 8,
  }) =>
      _repo.getWaterTestHistory(weeks: weeks);
}

class GetScheduledVisits {
  final CustomerRepo _repo;
  GetScheduledVisits(this._repo);

  Future<Result<ScheduledVisitsResModel>> invoke() =>
      _repo.getScheduledVisits();
}

class MarkVisitUnavailable {
  final CustomerRepo _repo;
  MarkVisitUnavailable(this._repo);

  Future<Result<VisitUnavailableResModel>> invoke({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  }) =>
      _repo.markVisitUnavailable(
        visitId: visitId,
        reason: reason,
        note: note,
        idempotencyKey: idempotencyKey,
      );
}

class MarkVisitAvailable {
  final CustomerRepo _repo;
  MarkVisitAvailable(this._repo);

  Future<Result<VisitAvailableResModel>> invoke({
    required String visitId,
    String? idempotencyKey,
  }) =>
      _repo.markVisitAvailable(
        visitId: visitId,
        idempotencyKey: idempotencyKey,
      );
}

class GetUpcomingVisitDetail {
  final CustomerRepo _repo;
  GetUpcomingVisitDetail(this._repo);

  Future<Result<UpcomingVisitResModel>> invoke({
    required String visitId,
  }) =>
      _repo.getUpcomingVisitDetail(visitId: visitId);
}

class UpdateVisitNote {
  final CustomerRepo _repo;
  UpdateVisitNote(this._repo);

  Future<Result<UpcomingVisitResModel>> invoke({
    required String visitId,
    required String note,
    String? idempotencyKey,
  }) =>
      _repo.updateVisitNote(
        visitId: visitId,
        note: note,
        idempotencyKey: idempotencyKey,
      );
}

class CreateServiceRequest {
  final CustomerRepo _repo;
  CreateServiceRequest(this._repo);

  Future<Result<ServiceRequestResModel>> invoke({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) =>
      _repo.createServiceRequest(
        body: body,
        idempotencyKey: idempotencyKey,
      );
}

class GetServiceRequestOptions {
  final CustomerRepo _repo;
  GetServiceRequestOptions(this._repo);

  Future<Result<ServiceRequestOptionsResModel>> invoke() =>
      _repo.getServiceRequestOptions();
}

class GetPhotoUploadUrl {
  final CustomerRepo _repo;
  GetPhotoUploadUrl(this._repo);

  Future<Result<UploadUrlResModel>> invoke({
    required String clientUuid,
  }) =>
      _repo.getPhotoUploadUrl(clientUuid: clientUuid);
}

class UploadPhotoBytes {
  final CustomerRepo _repo;
  UploadPhotoBytes(this._repo);

  Future<Result<void>> invoke({
    required String uploadUrl,
    required List<int> bytes,
  }) =>
      _repo.uploadPhotoBytes(
        uploadUrl: uploadUrl,
        bytes: bytes,
      );
}

class GetAddOns {
  final CustomerRepo _repo;
  GetAddOns(this._repo);

  Future<Result<AddOnsResModel>> invoke() =>
      _repo.getAddOns();
}

class GetAddOnDetail {
  final CustomerRepo _repo;
  GetAddOnDetail(this._repo);

  Future<Result<AddOnDetailResModel>> invoke({
    required String id,
  }) =>
      _repo.getAddOnDetail(id: id);
}

class QuoteAddOn {
  final CustomerRepo _repo;
  QuoteAddOn(this._repo);

  Future<Result<AddOnQuoteResModel>> invoke({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  }) =>
      _repo.quoteAddOn(
        addOnId: addOnId,
        paymentMethodId: paymentMethodId,
        idempotencyKey: idempotencyKey,
      );
}

class CreateAddOnOrder {
  final CustomerRepo _repo;
  CreateAddOnOrder(this._repo);

  Future<Result<AddOnOrderResModel>> invoke({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  }) =>
      _repo.createAddOnOrder(
        addOnId: addOnId,
        paymentMethodId: paymentMethodId,
        acceptedFeeInCents: acceptedFeeInCents,
        photoKeys: photoKeys,
        notes: notes,
        preferredDate: preferredDate,
        idempotencyKey: idempotencyKey,
      );
}

class CancelAddOnOrder {
  final CustomerRepo _repo;
  CancelAddOnOrder(this._repo);

  Future<Result<CancelAddOnOrderResModel>> invoke({
    required String workOrderId,
    String? idempotencyKey,
  }) =>
      _repo.cancelAddOnOrder(
        workOrderId: workOrderId,
        idempotencyKey: idempotencyKey,
      );
}

class GetQuotes {
  final CustomerRepo _repo;
  GetQuotes(this._repo);

  Future<Result<QuotesResModel>> invoke() =>
      _repo.getQuotes();
}

class ApproveQuote {
  final CustomerRepo _repo;
  ApproveQuote(this._repo);

  Future<Result<ApproveQuoteResModel>> invoke({
    required String quoteId,
    String? idempotencyKey,
  }) =>
      _repo.approveQuote(
        quoteId: quoteId,
        idempotencyKey: idempotencyKey,
      );
}

class DeclineQuote {
  final CustomerRepo _repo;
  DeclineQuote(this._repo);

  Future<Result<DeclineQuoteResModel>> invoke({
    required String quoteId,
    String? reason,
    String? idempotencyKey,
  }) =>
      _repo.declineQuote(
        quoteId: quoteId,
        reason: reason,
        idempotencyKey: idempotencyKey,
      );
}

class GetCustomerHistory {
  final CustomerRepo _repo;
  GetCustomerHistory(this._repo);

  Future<Result<CustomerHistoryResModel>> invoke({
    String? kind,
    int limit = 20,
  }) =>
      _repo.getCustomerHistory(
        kind: kind,
        limit: limit,
      );
}

class GetVisitDetail {
  final CustomerRepo _repo;
  GetVisitDetail(this._repo);

  Future<Result<VisitDetailResModel>> invoke({
    required String visitId,
  }) =>
      _repo.getVisitDetail(visitId: visitId);
}

class RateVisit {
  final CustomerRepo _repo;
  RateVisit(this._repo);

  Future<Result<RateVisitResModel>> invoke({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  }) =>
      _repo.rateVisit(
        visitId: visitId,
        rating: rating,
        feedback: feedback,
        idempotencyKey: idempotencyKey,
      );
}

class GetCustomerProfile {
  final CustomerRepo _repo;
  GetCustomerProfile(this._repo);

  Future<Result<CustomerProfileResModel>> invoke() =>
      _repo.getCustomerProfile();
}

class GetCustomerPlan {
  final CustomerRepo _repo;
  GetCustomerPlan(this._repo);

  Future<Result<CustomerPlanResModel>> invoke() =>
      _repo.getCustomerPlan();
}

class GetCustomerInvoices {
  final CustomerRepo _repo;
  GetCustomerInvoices(this._repo);

  Future<Result<CustomerInvoicesResModel>> invoke() =>
      _repo.getCustomerInvoices();
}

class LogoutUser {
  final CustomerRepo _repo;
  LogoutUser(this._repo);

  Future<Result<LogoutResModel>> invoke({
    required String refreshToken,
    String? idempotencyKey,
  }) =>
      _repo.logoutUser(
        refreshToken: refreshToken,
        idempotencyKey: idempotencyKey,
      );
}

class GetServiceStatus {
  final CustomerRepo _repo;
  GetServiceStatus(this._repo);

  Future<Result<ServiceStatusResModel>> invoke() =>
      _repo.getServiceStatus();
}

class GetCustomerLicence {
  final CustomerRepo _repo;
  GetCustomerLicence(this._repo);

  Future<Result<CustomerLicenceResModel>> invoke() =>
      _repo.getCustomerLicence();
}

class GetTechnicianProfile {
  final CustomerRepo _repo;
  GetTechnicianProfile(this._repo);

  Future<Result<TechnicianProfileResModel>> invoke({
    required String id,
  }) =>
      _repo.getTechnicianProfile(id: id);
}

class GetSupportReportOptions {
  final CustomerRepo _repo;
  GetSupportReportOptions(this._repo);

  Future<Result<SupportReportOptionsResModel>> invoke() =>
      _repo.getSupportReportOptions();
}

class CreateSupportReport {
  final CustomerRepo _repo;
  CreateSupportReport(this._repo);

  Future<Result<CreateSupportReportResModel>> invoke({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) =>
      _repo.createSupportReport(
        body: body,
        idempotencyKey: idempotencyKey,
      );
}

class SwitchCompany {
  final CustomerRepo _repo;
  SwitchCompany(this._repo);

  Future<Result<SwitchCompanyResModel>> invoke({
    required String companyId,
    String? idempotencyKey,
  }) =>
      _repo.switchCompany(
        companyId: companyId,
        idempotencyKey: idempotencyKey,
      );
}

class GetSupportMessages {
  final CustomerRepo _repo;
  GetSupportMessages(this._repo);

  Future<Result<SupportMessagesResModel>> invoke({
    int limit = 50,
    String? before,
  }) =>
      _repo.getSupportMessages(
        limit: limit,
        before: before,
      );
}

class GetSupportSocketAuth {
  final CustomerRepo _repo;
  GetSupportSocketAuth(this._repo);

  Future<Result<SupportSocketAuthResModel>> invoke() =>
      _repo.getSupportSocketAuth();
}

class GetChatPhotoUploadUrl {
  final CustomerRepo _repo;
  GetChatPhotoUploadUrl(this._repo);

  Future<Result<UploadUrlResModel>> invoke({
    required String clientUuid,
  }) =>
      _repo.getChatPhotoUploadUrl(clientUuid: clientUuid);
}

class SendSupportMessage {
  final CustomerRepo _repo;
  SendSupportMessage(this._repo);

  Future<Result<SendMessageResModel>> invoke({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  }) =>
      _repo.sendSupportMessage(
        body: body,
        clientUuid: clientUuid,
        attachmentStorageKey: attachmentStorageKey,
        idempotencyKey: idempotencyKey,
      );
}

class MarkSupportRead {
  final CustomerRepo _repo;
  MarkSupportRead(this._repo);

  Future<Result<MarkSupportReadResModel>> invoke() =>
      _repo.markSupportRead();
}

class GetCustomerPools {
  final CustomerRepo _repo;
  GetCustomerPools(this._repo);

  Future<Result<CustomerPoolsResModel>> invoke() =>
      _repo.getCustomerPools();
}*/