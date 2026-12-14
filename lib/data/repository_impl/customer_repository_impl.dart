import 'package:dio/dio.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../domain/model/customer_model/add_ons_model.dart';
import '../../../domain/model/customer_model/customer_company_model.dart';
import '../../../domain/model/customer_model/customer_history_model.dart';
import '../../../domain/model/customer_model/customer_home_model.dart';
import '../../../domain/model/customer_model/customer_invoices_model.dart';
import '../../../domain/model/customer_model/customer_licence_model.dart';
import '../../../domain/model/customer_model/customer_notification_model.dart';
import '../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../domain/model/customer_model/customer_pools_model.dart';
import '../../../domain/model/customer_model/customer_profile_model.dart';
import '../../../domain/model/customer_model/logout_model.dart';
import '../../../domain/model/customer_model/pool_health_model.dart';
import '../../../domain/model/customer_model/quote_model.dart';
import '../../../domain/model/customer_model/rate_visit_model.dart';
import '../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../domain/model/customer_model/service_request_model.dart';
import '../../../domain/model/customer_model/service_status_model.dart';
import '../../../domain/model/customer_model/support_chat_model.dart';
import '../../../domain/model/customer_model/support_report_model.dart';
import '../../../domain/model/customer_model/switch_company_model.dart';
import '../../../domain/model/customer_model/technician_profile_model.dart';
import '../../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../domain/model/customer_model/water_test_history_model.dart';
import '../../../domain/repo/customer_repo/customer_repo.dart';
import '../../domain/entity/customer_profile.dart';
import '../../domain/entity/pool_health.dart';
import '../../domain/entity/scheduled_visit.dart';
import '../data_source/remote/customer_data_source.dart';
import '../mapper/customer_profile_mapper.dart';
import '../mapper/pool_health_mapper.dart';
import '../mapper/scheduled_visits_mapper.dart';

class CustomerRepositoryImpl implements CustomerRepo {
  final CustomerDataSource customerDataSource;

  CustomerRepositoryImpl(this.customerDataSource);

  // Dashboard & Health
  @override
  Future<Result<CustomerHomeResModel>> getCustomerHome() =>
      _safeCall(customerDataSource.getCustomerHome);

  @override
  Future<Result<NotificationResModel>> getNotifications({int limit = 50}) =>
      _safeCall(() => customerDataSource.getNotifications(limit: limit));

  @override
  Future<Result<CustomerCompanyResModel>> getCustomerCompanies() =>
      _safeCall(customerDataSource.getCustomerCompanies);

  @override
  Future<Result<void>> markNotificationsRead({String? readThrough, String? notificationId}) =>
      _safeCall(() => customerDataSource.markNotificationsRead(readThrough: readThrough, notificationId: notificationId));
  @override
  Future<Result<Map<String, dynamic>>> getInvitations() =>
      _safeCall(customerDataSource.getInvitations);

  @override
  Future<Result<Map<String, dynamic>>> acceptInvitation({required String id}) =>
      _safeCall(() => customerDataSource.acceptInvitation(id: id));

  @override
  Future<Result<Map<String, dynamic>>> declineInvitation(
          {required String id}) =>
      _safeCall(() => customerDataSource.declineInvitation(id: id));

  @override
  Future<Result<PoolHealthResModel>> getPoolHealth() =>
      _safeCall(customerDataSource.getPoolHealth);

  @override
  Future<Result<WaterTestHistoryResModel>> getWaterTestHistory(
          {int weeks = 8}) =>
      _safeCall(() => customerDataSource.getWaterTestHistory(weeks: weeks));

  @override
  Future<Result<CustomerPoolsResModel>> getCustomerPools() =>
      _safeCall(customerDataSource.getCustomerPools);

  // Visits & Services
  @override
  Future<Result<ScheduledVisitsResModel>> getScheduledVisits() =>
      _safeCall(customerDataSource.getScheduledVisits);

  @override
  Future<Result<VisitUnavailableResModel>> markVisitUnavailable(
          {required String visitId,
          required String reason,
          String? note,
          String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.markVisitUnavailable(
          visitId: visitId,
          reason: reason,
          note: note,
          idempotencyKey: idempotencyKey));

  @override
  Future<Result<VisitAvailableResModel>> markVisitAvailable(
          {required String visitId, String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.markVisitAvailable(
          visitId: visitId, idempotencyKey: idempotencyKey));

  @override
  Future<Result<UpcomingVisitResModel>> getUpcomingVisitDetail(
          {required String visitId}) =>
      _safeCall(
          () => customerDataSource.getUpcomingVisitDetail(visitId: visitId));

  @override
  Future<Result<UpcomingVisitResModel>> updateVisitNote(
          {required String visitId,
          required String note,
          String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.updateVisitNote(
          visitId: visitId, note: note, idempotencyKey: idempotencyKey));

  @override
  Future<Result<CustomerHistoryResModel>> getCustomerHistory(
          {String? kind, int limit = 20}) =>
      _safeCall(() =>
          customerDataSource.getCustomerHistory(kind: kind, limit: limit));

  @override
  Future<Result<VisitDetailResModel>> getVisitDetail(
          {required String visitId}) =>
      _safeCall(() => customerDataSource.getVisitDetail(visitId: visitId));

  @override
  Future<Result<RateVisitResModel>> rateVisit(
          {required String visitId,
          required int rating,
          String? feedback,
          String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.rateVisit(
          visitId: visitId,
          rating: rating,
          feedback: feedback,
          idempotencyKey: idempotencyKey));

  @override
  Future<Result<ServiceRequestOptionsResModel>> getServiceRequestOptions() =>
      _safeCall(customerDataSource.getServiceRequestOptions);

  @override
  Future<Result<ServiceRequestResModel>> createServiceRequest(
          {required Map<String, dynamic> body, String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.createServiceRequest(
          body: body, idempotencyKey: idempotencyKey));

  // Add-ons & Orders
  @override
  Future<Result<AddOnsResModel>> getAddOns() =>
      _safeCall(customerDataSource.getAddOns);

  @override
  Future<Result<AddOnDetailResModel>> getAddOnDetail({required String id}) =>
      _safeCall(() => customerDataSource.getAddOnDetail(id: id));

  @override
  Future<Result<AddOnQuoteResModel>> quoteAddOn(
          {required String addOnId,
          String? paymentMethodId,
          String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.quoteAddOn(
          addOnId: addOnId,
          paymentMethodId: paymentMethodId,
          idempotencyKey: idempotencyKey));

  @override
  Future<Result<CancelAddOnOrderResModel>> cancelAddOnOrder(
          {required String workOrderId, String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.cancelAddOnOrder(
          workOrderId: workOrderId, idempotencyKey: idempotencyKey));

  @override
  Future<Result<UploadUrlResModel>> getPhotoUploadUrl(
          {required String clientUuid}) =>
      _safeCall(
          () => customerDataSource.getPhotoUploadUrl(clientUuid: clientUuid));

  @override
  Future<Result<void>> uploadPhotoBytes(
          {required String uploadUrl, required List<int> bytes}) =>
      _safeCall(() => customerDataSource.uploadPhotoBytes(
          uploadUrl: uploadUrl, bytes: bytes));

  @override
  Future<Result<AddOnOrderResModel>> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  }) async {
    try {
      final res = await customerDataSource.createAddOnOrder(
        addOnId: addOnId,
        paymentMethodId: paymentMethodId,
        acceptedFeeInCents: acceptedFeeInCents,
        photoKeys: photoKeys,
        notes: notes,
        preferredDate: preferredDate,
        idempotencyKey: idempotencyKey,
      );
      return Success(res);
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        return const FailureResult(FeeChangedFailure(
            "The fee has changed. Please review the updated total."));
      } else if (e.response?.statusCode == 429) {
        final retrySecs =
            e.response?.data?['details']?['retryAfterSeconds'] as int? ?? 60;
        return FailureResult(RateLimitFailure("Too many attempts.",
            retryAfterSeconds: retrySecs));
      }
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  // Quotes
  @override
  Future<Result<QuotesResModel>> getQuotes() =>
      _safeCall(customerDataSource.getQuotes);

  @override
  Future<Result<ApproveQuoteResModel>> approveQuote(
          {required String quoteId, String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.approveQuote(
          quoteId: quoteId, idempotencyKey: idempotencyKey));

  @override
  Future<Result<DeclineQuoteResModel>> declineQuote(
          {required String quoteId, String? reason, String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.declineQuote(
          quoteId: quoteId, reason: reason, idempotencyKey: idempotencyKey));

  // Profile & Status
  @override
  Future<Result<CustomerProfileResModel>> getCustomerProfile() =>
      _safeCall(customerDataSource.getCustomerProfile);

  @override
  Future<Result<CustomerPlanResModel>> getCustomerPlan() =>
      _safeCall(customerDataSource.getCustomerPlan);

  @override
  Future<Result<CustomerInvoicesResModel>> getCustomerInvoices() =>
      _safeCall(customerDataSource.getCustomerInvoices);

  @override
  Future<Result<LogoutResModel>> logoutUser(
          {required String refreshToken, String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.logoutUser(
          refreshToken: refreshToken, idempotencyKey: idempotencyKey));

  @override
  Future<Result<ServiceStatusResModel>> getServiceStatus() =>
      _safeCall(customerDataSource.getServiceStatus);

  @override
  Future<Result<CustomerLicenceResModel>> getCustomerLicence() =>
      _safeCall(customerDataSource.getCustomerLicence);

  @override
  Future<Result<TechnicianProfileResModel>> getTechnicianProfile(
          {required String id}) =>
      _safeCall(() => customerDataSource.getTechnicianProfile(id: id));

  @override
  Future<Result<SwitchCompanyResModel>> switchCompany(
          {required String companyId, String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.switchCompany(
          companyId: companyId, idempotencyKey: idempotencyKey));

  // Support
  @override
  Future<Result<SupportReportOptionsResModel>> getSupportReportOptions() =>
      _safeCall(customerDataSource.getSupportReportOptions);

  @override
  Future<Result<CreateSupportReportResModel>> createSupportReport(
          {required Map<String, dynamic> body, String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.createSupportReport(
          body: body, idempotencyKey: idempotencyKey));

  @override
  Future<Result<SupportMessagesResModel>> getSupportMessages(
          {int limit = 50, String? before}) =>
      _safeCall(() =>
          customerDataSource.getSupportMessages(limit: limit, before: before));

  @override
  Future<Result<SupportSocketAuthResModel>> getSupportSocketAuth() =>
      _safeCall(customerDataSource.getSupportSocketAuth);

  @override
  Future<Result<UploadUrlResModel>> getChatPhotoUploadUrl(
          {required String clientUuid}) =>
      _safeCall(() =>
          customerDataSource.getChatPhotoUploadUrl(clientUuid: clientUuid));

  @override
  Future<Result<SendMessageResModel>> sendSupportMessage(
          {required String body,
          required String clientUuid,
          String? attachmentStorageKey,
          String? idempotencyKey}) =>
      _safeCall(() => customerDataSource.sendSupportMessage(
          body: body,
          clientUuid: clientUuid,
          attachmentStorageKey: attachmentStorageKey,
          idempotencyKey: idempotencyKey));

  @override
  Future<Result<MarkSupportReadResModel>> markSupportRead() =>
      _safeCall(customerDataSource.markSupportRead);

  // Entities & Mappers
  @override
  Future<Result<ScheduledVisitsEntity>> getScheduledVisitsData() async {
    try {
      final dto = await customerDataSource.getScheduledVisits();
      if (dto.data == null)
        return const FailureResult(ServerFailure("No scheduled visits data."));
      return Success(dto.data!.toDomain());
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<PoolHealthEntity>> getPoolHealthData() async {
    try {
      final dto = await customerDataSource.getPoolHealth();
      if (dto.data == null)
        return const FailureResult(ServerFailure("No pool health data."));
      return Success(dto.data!.toDomain());
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<CustomerProfileEntity>> getCustomerProfileData() async {
    try {
      final dto = await customerDataSource.getCustomerProfile();
      if (dto.data == null)
        return const FailureResult(ServerFailure("No profile data found."));
      return Success(dto.data!.toDomain());
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  // Safe Execution & Exception Mapping
  Future<Result<T>> _safeCall<T>(Future<T> Function() call) async {
    try {
      final res = await call();
      return Success(res);
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  Failure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final msg = e.response?.data?['message']?.toString() ?? 'Server error';
        if (statusCode == 401) return const UnauthorizedFailure();
        if (statusCode == 422)
          return ValidationFailure(msg, statusCode: statusCode);
        return ServerFailure(msg, statusCode: statusCode);
      default:
        return UnknownFailure(e.message ?? 'Network error');
    }
  }
}

/*import 'package:dio/dio.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../domain/model/customer_model/add_ons_model.dart';
import '../../../domain/model/customer_model/customer_company_model.dart';
import '../../../domain/model/customer_model/customer_history_model.dart';
import '../../../domain/model/customer_model/customer_home_model.dart';
import '../../../domain/model/customer_model/customer_invoices_model.dart';
import '../../../domain/model/customer_model/customer_licence_model.dart';
import '../../../domain/model/customer_model/customer_notification_model.dart';
import '../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../domain/model/customer_model/customer_pools_model.dart';
import '../../../domain/model/customer_model/customer_profile_model.dart';
import '../../../domain/model/customer_model/logout_model.dart';
import '../../../domain/model/customer_model/pool_health_model.dart';
import '../../../domain/model/customer_model/quote_model.dart';
import '../../../domain/model/customer_model/rate_visit_model.dart';
import '../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../domain/model/customer_model/service_request_model.dart';
import '../../../domain/model/customer_model/service_status_model.dart';
import '../../../domain/model/customer_model/support_chat_model.dart';
import '../../../domain/model/customer_model/support_report_model.dart';
import '../../../domain/model/customer_model/switch_company_model.dart';
import '../../../domain/model/customer_model/technician_profile_model.dart';
import '../../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../domain/model/customer_model/water_test_history_model.dart';
import '../../../domain/repo/customer_repo/customer_repo.dart';
import '../../domain/entity/customer_profile.dart';
import '../../domain/entity/pool_health.dart';
import '../../domain/entity/scheduled_visit.dart';
import '../data_source/remote/customer_data_source.dart';
import '../mapper/customer_profile_mapper.dart';
import '../mapper/pool_health_mapper.dart';
import '../mapper/scheduled_visits_mapper.dart';

class CustomerRepositoryImpl implements CustomerRepo {
  final CustomerDataSource customerDataSource;

  CustomerRepositoryImpl(this.customerDataSource);

  @override
  Future<Result<CustomerHomeResModel>> getCustomerHome() async {
    return _safeCall(() => customerDataSource.getCustomerHome());
  }

  @override
  Future<Result<NotificationResModel>> getNotifications({int limit = 50}) async {
    return _safeCall(() => customerDataSource.getNotifications(limit: limit));
  }

  @override
  Future<Result<CustomerCompanyResModel>> getCustomerCompanies() async {
    return _safeCall(() => customerDataSource.getCustomerCompanies());
  }

  @override
  Future<Result<void>> markNotificationsRead() async {
    return _safeCall(() => customerDataSource.markNotificationsRead());
  }

  @override
  Future<Result<Map<String, dynamic>>> getInvitations() async {
    return _safeCall(() => customerDataSource.getInvitations());
  }

  @override
  Future<Result<Map<String, dynamic>>> acceptInvitation({required String id}) async {
    return _safeCall(() => customerDataSource.acceptInvitation(id: id));
  }

  @override
  Future<Result<Map<String, dynamic>>> declineInvitation({required String id}) async {
    return _safeCall(() => customerDataSource.declineInvitation(id: id));
  }

  @override
  Future<Result<PoolHealthResModel>> getPoolHealth() async {
    return _safeCall(() => customerDataSource.getPoolHealth());
  }

  @override
  Future<Result<WaterTestHistoryResModel>> getWaterTestHistory({int weeks = 8}) async {
    return _safeCall(() => customerDataSource.getWaterTestHistory(weeks: weeks));
  }

  @override
  Future<Result<ScheduledVisitsResModel>> getScheduledVisits() async {
    return _safeCall(() => customerDataSource.getScheduledVisits());
  }

  @override
  Future<Result<VisitUnavailableResModel>> markVisitUnavailable({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.markVisitUnavailable(
      visitId: visitId,
      reason: reason,
      note: note,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<VisitAvailableResModel>> markVisitAvailable({
    required String visitId,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.markVisitAvailable(
      visitId: visitId,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<UpcomingVisitResModel>> getUpcomingVisitDetail({required String visitId}) async {
    return _safeCall(() => customerDataSource.getUpcomingVisitDetail(visitId: visitId));
  }

  @override
  Future<Result<UpcomingVisitResModel>> updateVisitNote({
    required String visitId,
    required String note,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.updateVisitNote(
      visitId: visitId,
      note: note,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<ServiceRequestResModel>> createServiceRequest({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.createServiceRequest(
      body: body,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<ServiceRequestOptionsResModel>> getServiceRequestOptions() async {
    return _safeCall(() => customerDataSource.getServiceRequestOptions());
  }

  @override
  Future<Result<UploadUrlResModel>> getPhotoUploadUrl({required String clientUuid}) async {
    return _safeCall(() => customerDataSource.getPhotoUploadUrl(clientUuid: clientUuid));
  }

  @override
  Future<Result<void>> uploadPhotoBytes({
    required String uploadUrl,
    required List<int> bytes,
  }) async {
    return _safeCall(() => customerDataSource.uploadPhotoBytes(
      uploadUrl: uploadUrl,
      bytes: bytes,
    ));
  }

  @override
  Future<Result<AddOnsResModel>> getAddOns() async {
    return _safeCall(() => customerDataSource.getAddOns());
  }

  @override
  Future<Result<AddOnDetailResModel>> getAddOnDetail({required String id}) async {
    return _safeCall(() => customerDataSource.getAddOnDetail(id: id));
  }

  @override
  Future<Result<AddOnQuoteResModel>> quoteAddOn({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.quoteAddOn(
      addOnId: addOnId,
      paymentMethodId: paymentMethodId,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<AddOnOrderResModel>> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  }) async {
    try {
      final res = await customerDataSource.createAddOnOrder(
        addOnId: addOnId,
        paymentMethodId: paymentMethodId,
        acceptedFeeInCents: acceptedFeeInCents,
        photoKeys: photoKeys,
        notes: notes,
        preferredDate: preferredDate,
        idempotencyKey: idempotencyKey,
      );
      return Success(res);
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        return const FailureResult(
          FeeChangedFailure("The fee has changed. Please review the updated total."),
        );
      } else if (e.response?.statusCode == 429) {
        final retrySecs = e.response?.data?['details']?['retryAfterSeconds'] as int? ?? 60;
        return FailureResult(
          RateLimitFailure("Too many attempts.", retryAfterSeconds: retrySecs),
        );
      }
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<CancelAddOnOrderResModel>> cancelAddOnOrder({
    required String workOrderId,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.cancelAddOnOrder(
      workOrderId: workOrderId,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<QuotesResModel>> getQuotes() async {
    return _safeCall(() => customerDataSource.getQuotes());
  }

  @override
  Future<Result<ApproveQuoteResModel>> approveQuote({
    required String quoteId,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.approveQuote(
      quoteId: quoteId,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<DeclineQuoteResModel>> declineQuote({
    required String quoteId,
    String? reason,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.declineQuote(
      quoteId: quoteId,
      reason: reason,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<CustomerHistoryResModel>> getCustomerHistory({
    String? kind,
    int limit = 20,
  }) async {
    return _safeCall(() => customerDataSource.getCustomerHistory(
      kind: kind,
      limit: limit,
    ));
  }

  @override
  Future<Result<VisitDetailResModel>> getVisitDetail({required String visitId}) async {
    return _safeCall(() => customerDataSource.getVisitDetail(visitId: visitId));
  }

  @override
  Future<Result<RateVisitResModel>> rateVisit({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.rateVisit(
      visitId: visitId,
      rating: rating,
      feedback: feedback,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<CustomerProfileResModel>> getCustomerProfile() async {
    return _safeCall(() => customerDataSource.getCustomerProfile());
  }

  @override
  Future<Result<CustomerPlanResModel>> getCustomerPlan() async {
    return _safeCall(() => customerDataSource.getCustomerPlan());
  }

  @override
  Future<Result<CustomerInvoicesResModel>> getCustomerInvoices() async {
    return _safeCall(() => customerDataSource.getCustomerInvoices());
  }

  @override
  Future<Result<LogoutResModel>> logoutUser({
    required String refreshToken,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.logoutUser(
      refreshToken: refreshToken,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<ServiceStatusResModel>> getServiceStatus() async {
    return _safeCall(() => customerDataSource.getServiceStatus());
  }

  @override
  Future<Result<CustomerLicenceResModel>> getCustomerLicence() async {
    return _safeCall(() => customerDataSource.getCustomerLicence());
  }

  @override
  Future<Result<TechnicianProfileResModel>> getTechnicianProfile({required String id}) async {
    return _safeCall(() => customerDataSource.getTechnicianProfile(id: id));
  }

  @override
  Future<Result<SupportReportOptionsResModel>> getSupportReportOptions() async {
    return _safeCall(() => customerDataSource.getSupportReportOptions());
  }

  @override
  Future<Result<CreateSupportReportResModel>> createSupportReport({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.createSupportReport(
      body: body,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<SwitchCompanyResModel>> switchCompany({
    required String companyId,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.switchCompany(
      companyId: companyId,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<SupportMessagesResModel>> getSupportMessages({
    int limit = 50,
    String? before,
  }) async {
    return _safeCall(() => customerDataSource.getSupportMessages(
      limit: limit,
      before: before,
    ));
  }

  @override
  Future<Result<SupportSocketAuthResModel>> getSupportSocketAuth() async {
    return _safeCall(() => customerDataSource.getSupportSocketAuth());
  }

  @override
  Future<Result<UploadUrlResModel>> getChatPhotoUploadUrl({required String clientUuid}) async {
    return _safeCall(() => customerDataSource.getChatPhotoUploadUrl(clientUuid: clientUuid));
  }

  @override
  Future<Result<SendMessageResModel>> sendSupportMessage({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  }) async {
    return _safeCall(() => customerDataSource.sendSupportMessage(
      body: body,
      clientUuid: clientUuid,
      attachmentStorageKey: attachmentStorageKey,
      idempotencyKey: idempotencyKey,
    ));
  }

  @override
  Future<Result<MarkSupportReadResModel>> markSupportRead() async {
    return _safeCall(() => customerDataSource.markSupportRead());
  }

  @override
  Future<Result<CustomerPoolsResModel>> getCustomerPools() async {
    return _safeCall(() => customerDataSource.getCustomerPools());
  }

  @override
  Future<Result<ScheduledVisitsEntity>> getScheduledVisitsData() async {
    try {
      final dto = await customerDataSource.getScheduledVisits();
      if (dto.data == null) {
        return const FailureResult(ServerFailure("No scheduled visits data."));
      }
      return Success(dto.data!.toDomain());
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<PoolHealthEntity>> getPoolHealthData() async {
    try {
      final dto = await customerDataSource.getPoolHealth();
      if (dto.data == null) {
        return const FailureResult(ServerFailure("No pool health data."));
      }
      return Success(dto.data!.toDomain());
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<CustomerProfileEntity>> getCustomerProfileData() async {
    try {
      final dto = await customerDataSource.getCustomerProfile();
      if (dto.data == null) {
        return const FailureResult(ServerFailure("No profile data found."));
      }
      return Success(dto.data!.toDomain());
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  // Helper method for executing remote calls safely & mapping DioException
  Future<Result<T>> _safeCall<T>(Future<T> Function() call) async {
    try {
      final res = await call();
      return Success(res);
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  Failure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final msg = e.response?.data?['message']?.toString() ?? 'Server error';
        if (statusCode == 401) return const UnauthorizedFailure();
        if (statusCode == 422) return ValidationFailure(msg, statusCode: statusCode);
        return ServerFailure(msg, statusCode: statusCode);
      default:
        return UnknownFailure(e.message ?? 'Network error');
    }
  }
}*/