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
import '../../data/data_source/remote/settings_remote_data_source.dart';
import '../../domain/use_case/customer/notifications/accept_invitation_use_case.dart';
import '../../domain/use_case/customer/notifications/decline_invitation_use_case.dart';
import '../../domain/use_case/customer/notifications/mark_notifications_read_use_case.dart';
import '../../domain/use_case/customer/pool_health/get_customer_pools_use_case.dart';
import '../../domain/use_case/customer/profile/get_customer_profile_use_case.dart';
import '../../domain/use_case/customer/support/get_chat_photo_upload_url_use_case.dart';
import '../../domain/use_case/customer/visits/get_upcoming_visit_detail_use_case.dart';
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
import '../../presentation/screen/customer/notifications/bloc/notification_bloc.dart';
import '../../presentation/screen/customer/upcoming_visit/bloc/upcoming_visit_bloc.dart';
import 'package:flutter_skeleton/domain/use_case/customer/pool_health/get_pool_health_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/pool_health/get_water_test_history_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/profile/get_customer_invoices_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/profile/get_customer_plan_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/profile/logout_user_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/quotes/approve_quote_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/quotes/decline_quote_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/quotes/get_quotes_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/services/create_service_request_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/services/get_service_request_options_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/create_support_report_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/get_support_messages_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/get_support_report_options_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/support/send_support_message_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/switch_company/switch_company_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/get_customer_history_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/get_scheduled_visits_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/get_visit_detail_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/mark_visit_available_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/mark_visit_unavailable_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/rate_visit_use_case.dart';
import 'package:flutter_skeleton/domain/use_case/customer/visits/update_visit_note_use_case.dart';
import 'package:flutter_skeleton/presentation/screen/customer/add_on_checkout_sheet/bloc/add_on_checkout_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/approve_quote/bloc/quotes_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/dashboard/bloc/customer_home_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/filter_deep_clean/bloc/add_on_detail_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/green_pool_recovery/bloc/green_pool_recovery_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/history/bloc/history_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/licence_insurance/bloc/licence_insurance_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_care_support/bloc/support_chat_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_equipment/bloc/pool_equipment_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_health/bloc/pool_health_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/problem_with_company/bloc/problem_with_company_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/profile/bloc/profile_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/rate_technician/bloc/rate_visit_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/request_service/bloc/request_service_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/scheduled_visits/bloc/scheduled_visits_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/service_company/bloc/customer_company_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/service_paused/bloc/service_status_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/services/bloc/services_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/switch_company/bloc/switch_company_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/technician_profile/bloc/technician_profile_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/visit_detail/bloc/visit_detail_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/water_test/bloc/water_test_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../presentation/screen/customer_billing/invoice_detail/bloc/invoice_detail_bloc.dart';
import '../../presentation/screen/customer_billing/invoices/bloc/invoices_bloc.dart';
import '../../presentation/screen/customer_billing/my_plan/bloc/my_plan_bloc.dart';
import '../../presentation/screen/customer_billing/pay_invoice_sheet/bloc/pay_invoice_bloc.dart';
import '../../presentation/screen/customer_billing/payment_methods/bloc/payment_methods_bloc.dart';
import '../../presentation/screen/customer_settings_legal/delete_account/bloc/delete_account_bloc.dart';
import '../../presentation/screen/customer_settings_legal/legal_and_documents/bloc/legal_documents_bloc.dart';
import '../../presentation/screen/customer_settings_legal/settings/bloc/settings_bloc.dart';
import '../../presentation/screen/help_and_change_password/help_and_support/bloc/help_and_support_bloc.dart';

extension BlocsDi on GetIt {
  void registerBlocs() {
    registerFactory(() => AddOnCheckoutBloc(get<QuoteAddOnUseCase>(), get<SubmitAddOnOrderUseCase>()));
    registerFactory(
          () => CustomerHomeBloc(
        get<GetCustomerHomeUseCase>(),
        get<GetNotificationsUseCase>(),
        get<GetCustomerCompaniesUseCase>(),
      ),
    );
    registerFactory(
          () => NotificationBloc(
        get<GetNotificationsUseCase>(),
        get<MarkNotificationsReadUseCase>(),
        get<AcceptInvitationUseCase>(),
        get<DeclineInvitationUseCase>(),
      ),
    );registerFactory(() => QuotesBloc(get<GetQuotesUseCase>(), get<ApproveQuoteUseCase>(), get<DeclineQuoteUseCase>()));
    registerFactory(() => CustomerHistoryBloc(get<GetCustomerHistoryUseCase>()));
    registerFactory(() => VisitDetailBloc(get<GetVisitDetailUseCase>()));
    registerFactory(() => SupportChatBloc(
      get<GetSupportMessagesUseCase>(),
      get<GetChatPhotoUploadUrlUseCase>(),
      get<UploadPhotoBytesUseCase>(),
      get<SendSupportMessageUseCase>(),
    ));
    registerFactory(() => PoolHealthBloc(get<GetPoolHealthUseCase>()));
    registerFactory(() => SwitchCompanyBloc(get<GetCustomerCompaniesUseCase>(), get<SwitchCompanyUseCase>()));
    registerFactory(() => AddOnDetailBloc(get<GetAddOnDetailUseCase>()));
    registerFactory(() => GreenPoolRecoveryBloc(
      get<GetAddOnsUseCase>(),
      get<GetAddOnDetailUseCase>(),
      get<GetPhotoUploadUrlUseCase>(),
      get<UploadPhotoBytesUseCase>(),
      get<SubmitAddOnOrderUseCase>(),
    ));
    registerFactory(() => LicenceInsuranceBloc(get<GetCustomerLicenceUseCase>()));
    registerFactory(() => PoolEquipmentBloc(get<GetCustomerPoolsUseCase>()));
    registerFactory(
          () => ProblemWithCompanyBloc(
        get<GetSupportReportOptionsUseCase>(),
        get<CreateSupportReportUseCase>(),
        get<GetPhotoUploadUrlUseCase>(),
        get<UploadPhotoBytesUseCase>(),
      ),
    );
    registerFactory(() => ProfileBloc(
      get<GetCustomerProfileUseCase>(),
      get<GetCustomerPlanUseCase>(),
      get<GetCustomerInvoicesUseCase>(),
      get<GetNotificationsUseCase>(),
      get<LogoutUserUseCase>(),
    ));
    registerFactory(() => RateVisitBloc(get<RateVisitUseCase>()));
    registerFactory(() => RequestServiceBloc(
      get<GetServiceRequestOptionsUseCase>(),
      get<GetPhotoUploadUrlUseCase>(),
      get<UploadPhotoBytesUseCase>(),
      get<CreateServiceRequestUseCase>(),
    ));
    registerFactory(() => ScheduledVisitsBloc(
      get<GetScheduledVisitsUseCase>(),
      get<MarkVisitUnavailableUseCase>(),
      get<MarkVisitAvailableUseCase>(),
    ));
    registerFactory(() => CustomerCompanyBloc(get<GetCustomerCompaniesUseCase>()));
    registerFactory(() => ServiceStatusBloc(get<GetServiceStatusUseCase>()));
    registerFactory(() => ServicesBloc(get<GetAddOnsUseCase>()));
    registerFactory(() => TechnicianProfileBloc(get<GetTechnicianProfileUseCase>()));
    registerFactory(() => UpcomingVisitBloc(
      get<GetUpcomingVisitDetailUseCase>(),
      get<UpdateVisitNoteUseCase>(),
      get<CreateServiceRequestUseCase>(),
    ));
    registerFactory(() => WaterTestBloc(get<GetWaterTestHistoryUseCase>()));
    registerFactory(
          () => PaymentMethodBloc(
        get<GetPaymentMethodsUseCase>(),
        get<AddPaymentMethodUseCase>(),
        get<UpdatePaymentMethodUseCase>(),
        get<RemovePaymentMethodUseCase>(),
      ),
    );
    registerFactory(() => InvoicesBloc(get<GetCustomerInvoicesUseCase>()));
    registerFactory(() => InvoiceDetailBloc(
      get<GetInvoiceDetailUseCase>(),
      get<DownloadInvoicePdfUseCase>(),
    ));
    registerFactory(() => PayInvoiceBloc(
      get<GetInvoiceFeeQuoteUseCase>(),
      get<PayInvoiceUseCase>(),
      get<GetPayAllQuoteUseCase>(),
      get<PayAllInvoicesUseCase>(),
    ));
    registerFactory(() => MyPlanBloc(
      get<GetCustomerPlanUseCase>(),
      get<RequestPlanChangeUseCase>(),
    ));
    registerFactory(
          () => LegalDocumentsBloc(
        get<GetLegalDocumentsUseCase>(),
        get<GetLegalDocumentUseCase>(),
      ),
    );
    registerFactory(
          () => HelpAndSupportBloc(
        get<GetHelpAndSupportUseCase>(),
      ),
    );
    registerFactory(() => SettingsBloc(get<SettingsRemoteDataSource>()));
    registerFactory(() => DeleteAccountBloc(get<DeleteAccountUseCase>()));
  }
}