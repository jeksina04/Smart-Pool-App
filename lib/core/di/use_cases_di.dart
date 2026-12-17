import 'package:get_it/get_it.dart';

import '../../domain/repo/customer_billing_repo/customer_billing_repo.dart';
import '../../domain/repo/customer_repo/customer_repo.dart';

import 'package:flutter_skeleton/domain/use_case/customer/add_ons/cancel_add_on_order_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/add_ons/get_add_on_detail_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/add_ons/get_add_ons_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/add_ons/quote_add_on_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/add_ons/submit_add_on_order_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/company/get_customer_licence_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/company/get_service_status_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/company/get_technician_profile_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/dashboard/get_customer_companies_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/dashboard/get_customer_home_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/dashboard/get_notifications_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/media/get_photo_upload_url_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/media/upload_photo_bytes_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/notifications/accept_invitation_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/notifications/decline_invitation_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/notifications/get_invitations_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/notifications/mark_notifications_read_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/pool_health/get_customer_pools_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/pool_health/get_pool_health_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/pool_health/get_water_test_history_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/profile/get_customer_invoices_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/profile/get_customer_plan_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/profile/get_customer_profile_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/profile/logout_user_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/quotes/approve_quote_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/quotes/decline_quote_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/quotes/get_quotes_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/services/create_service_request_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/services/get_service_request_options_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/create_support_report_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/get_chat_photo_upload_url_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/get_support_messages_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/get_support_report_options_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/get_support_socket_auth_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/mark_support_read_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/send_support_message_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/switch_company/switch_company_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/get_customer_history_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/get_scheduled_visits_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/get_upcoming_visit_detail_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/get_visit_detail_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/mark_visit_available_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/mark_visit_unavailable_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/rate_visit_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/update_visit_note_use_case.dart';

import '../../domain/use_case/customer_billing/invoice_detail/download_invoice_pdf_use_case.dart';
import '../../domain/use_case/customer_billing/invoice_detail/get_invoice_detail_use_case.dart';
import '../../domain/use_case/customer_billing/my_plan/request_plan_change_use_case.dart';
import '../../domain/use_case/customer_billing/pay_invoice/get_invoice_fee_quote_use_case.dart';
import '../../domain/use_case/customer_billing/pay_invoice/get_pay_all_quote_use_case.dart';
import '../../domain/use_case/customer_billing/pay_invoice/pay_all_invoices_use_case.dart';
import '../../domain/use_case/customer_billing/pay_invoice/pay_invoice_use_case.dart';
import '../../domain/use_case/customer_billing/payment_method/add_payment_metod_use_case.dart';
import '../../domain/use_case/customer_billing/payment_method/get_payment_method_use_case.dart';
import '../../domain/use_case/customer_billing/payment_method/remove_payment_method_use_case.dart';
import '../../domain/use_case/customer_billing/payment_method/update_payment_method_use_case.dart';
import '../../domain/use_case/customer_settings_legal/delete_account/delete_account_use_case.dart';
import '../../domain/use_case/customer_settings_legal/legal_documents/get_legal_document_use_case.dart';
import '../../domain/use_case/customer_settings_legal/legal_documents/get_legal_documents_use_case.dart';
import '../../domain/use_case/help_and_support/get_help_and_support_use_case.dart';

extension UseCasesDi on GetIt {
  void registerUseCases() {
    final repo = get<CustomerRepo>();
    final billingRepo = get<CustomerBillingRepo>();

    // Dashboard
    registerFactory(() => GetCustomerHomeUseCase(repo));
    registerFactory(() => GetNotificationsUseCase(repo));
    registerFactory(() => GetCustomerCompaniesUseCase(repo));

    // Notifications
    registerFactory(() => MarkNotificationsReadUseCase(repo));
    registerFactory(() => GetInvitationsUseCase(repo));
    registerFactory(() => AcceptInvitationUseCase(repo));
    registerFactory(() => DeclineInvitationUseCase(repo));

    // Media
    registerFactory(() => GetPhotoUploadUrlUseCase(repo));
    registerFactory(() => UploadPhotoBytesUseCase(repo));

    // Add-ons
    registerFactory(() => GetAddOnsUseCase(repo));
    registerFactory(() => GetAddOnDetailUseCase(repo));
    registerFactory(() => QuoteAddOnUseCase(repo));
    registerFactory(() => SubmitAddOnOrderUseCase(repo));
    registerFactory(() => CancelAddOnOrderUseCase(repo));

    // Quotes
    registerFactory(() => GetQuotesUseCase(repo));
    registerFactory(() => ApproveQuoteUseCase(repo));
    registerFactory(() => DeclineQuoteUseCase(repo));

    // Visits
    registerFactory(() => GetScheduledVisitsUseCase(repo));
    registerFactory(() => MarkVisitUnavailableUseCase(repo));
    registerFactory(() => MarkVisitAvailableUseCase(repo));
    registerFactory(() => GetUpcomingVisitDetailUseCase(repo));
    registerFactory(() => UpdateVisitNoteUseCase(repo));
    registerFactory(() => GetCustomerHistoryUseCase(repo));
    registerFactory(() => GetVisitDetailUseCase(repo));
    registerFactory(() => RateVisitUseCase(repo));

    // Services
    registerFactory(() => GetServiceRequestOptionsUseCase(repo));
    registerFactory(() => CreateServiceRequestUseCase(repo));

    // Pool Health & Equipment
    registerFactory(() => GetPoolHealthUseCase(repo));
    registerFactory(() => GetWaterTestHistoryUseCase(repo));
    registerFactory(() => GetCustomerPoolsUseCase(repo));

    // Profile
    registerFactory(() => GetCustomerProfileUseCase(repo));
    registerFactory(() => GetCustomerPlanUseCase(repo));
    registerFactory(() => GetCustomerInvoicesUseCase(repo));
    registerFactory(() => LogoutUserUseCase(repo));

    // Support
    registerFactory(() => GetSupportMessagesUseCase(repo));
    registerFactory(() => SendSupportMessageUseCase(repo));
    registerFactory(() => GetSupportSocketAuthUseCase(repo));
    registerFactory(() => GetChatPhotoUploadUrlUseCase(repo));
    registerFactory(() => MarkSupportReadUseCase(repo));
    registerFactory(() => GetSupportReportOptionsUseCase(repo));
    registerFactory(() => CreateSupportReportUseCase(repo));

    // Company & Technician
    registerFactory(() => SwitchCompanyUseCase(repo));
    registerFactory(() => GetServiceStatusUseCase(repo));
    registerFactory(() => GetCustomerLicenceUseCase(repo));
    registerFactory(() => GetTechnicianProfileUseCase(repo));

    // Payment Methods
    registerFactory(() => GetPaymentMethodsUseCase(billingRepo));
    registerFactory(() => AddPaymentMethodUseCase(billingRepo));
    registerFactory(() => UpdatePaymentMethodUseCase(billingRepo));
    registerFactory(() => RemovePaymentMethodUseCase(billingRepo));

    // Invoice Detail
    registerFactory(() => GetInvoiceDetailUseCase(billingRepo));
    registerFactory(() => DownloadInvoicePdfUseCase(billingRepo));

    // Pay Invoice
    registerFactory(() => GetInvoiceFeeQuoteUseCase(billingRepo));
    registerFactory(() => PayInvoiceUseCase(billingRepo));
    registerFactory(() => GetPayAllQuoteUseCase(billingRepo));
    registerFactory(() => PayAllInvoicesUseCase(billingRepo));
    registerFactory(() => RequestPlanChangeUseCase(billingRepo));

    // Legal & Documents
    registerFactory(() => GetLegalDocumentsUseCase(repo));
    registerFactory(() => GetLegalDocumentUseCase(repo));

    // Help & Support
    registerFactory(() => GetHelpAndSupportUseCase(repo));

    // Delete Account
    registerFactory(() => DeleteAccountUseCase(repo));
  }
}