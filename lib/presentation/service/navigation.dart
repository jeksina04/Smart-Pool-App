import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/filter_deep_clean/filter_deep_clean_page.dart';
import 'package:flutter_skeleton/presentation/screen/customer_settings_legal/legal_and_documents/legal_and_documents.dart';
import 'package:flutter_skeleton/presentation/screen/customer_settings_legal/terms_and_conditions/terms_and_conditions.dart';
import 'package:flutter_skeleton/presentation/screen/help_and_change_password/change_password/change_password.dart';
import 'package:flutter_skeleton/presentation/screen/login/login_page.dart';
import 'package:flutter_skeleton/presentation/screen/register/register_page.dart';
import 'package:get_it/get_it.dart';

import '../../domain/interactor/interactor.dart';
import '../screen/customer/approve_quote/approve_quote_page.dart';
import '../screen/customer/dashboard/dashboard_page.dart';
import '../screen/customer/equipment_inspection/equipment_inspection_page.dart';
import '../screen/customer/green_pool_recovery/green_pool_recovery_page.dart';
import '../screen/customer/history/history_page.dart';
import '../screen/customer/licence_insurance/licence_insurance_page.dart';
import '../screen/customer/notifications/notifications_page.dart';
import '../screen/customer/photo_viewer/photo_viewer_page.dart';
import '../screen/customer/pool_care_support/pool_care_support_page.dart';
import '../screen/customer/pool_equipment/pool_equipment_page.dart';
import '../screen/customer/pool_health/pool_health_page.dart';
import '../screen/customer/problem_with_company/problem_with_company_page.dart';
import '../screen/customer/profile/profile_page.dart';
import '../screen/customer/rate_technician/rate_technician_page.dart';
import '../screen/customer/report_issue/report_issue_page.dart';
import '../screen/customer/request_service/request_service_page.dart';
import '../screen/customer/scheduled_visits/scheduled_visits_page.dart';
import '../screen/customer/service_company/service_company.dart';
import '../screen/customer/service_paused/service_paused_page.dart';
import '../screen/customer/services/services_page.dart';
import '../screen/customer/switch_company/switch_company_page.dart';
import '../screen/customer/technician_profile/technician_profile_page.dart';
import '../screen/customer/upcoming_visit/upcoming_visit_page.dart';
import '../screen/customer/visit_detail/visit_detail_page.dart';
import '../screen/customer/water_test/water_test_page.dart';
import '../screen/customer_billing/how_to_pay/how_to_pay_page.dart';
import '../screen/customer_billing/invoice_detail/bloc/invoice_detail_bloc.dart';
import '../screen/customer_billing/invoice_detail/bloc/invoice_detail_event.dart';
import '../screen/customer_billing/invoice_detail/invoice_detail_page.dart';
import '../screen/customer_billing/invoices/invoices_page.dart';
import '../screen/customer_billing/my_plan/bloc/my_plan_bloc.dart';
import '../screen/customer_billing/my_plan/bloc/my_plan_event.dart';
import '../screen/customer_billing/my_plan/my_plan_page.dart';
import '../screen/customer_billing/payment_methods/bloc/payment_methods_bloc.dart';
import '../screen/customer_billing/payment_methods/payment_methods_page.dart';
import '../screen/customer_billing/refer_a_friend/refer_a_friend.dart';
import '../screen/customer_settings_legal/delete_account/bloc/delete_account_bloc.dart';
import '../screen/customer_settings_legal/delete_account/delete_account.dart';
import '../screen/customer_settings_legal/legal_and_documents/bloc/legal_documents_bloc.dart';
import '../screen/customer_settings_legal/legal_and_documents/bloc/legal_documents_event.dart';
import '../screen/customer_settings_legal/settings/bloc/settings_bloc.dart';
import '../screen/customer_settings_legal/settings/bloc/settings_event.dart';
import '../screen/customer_settings_legal/settings/settings_page.dart';
import '../screen/help_and_change_password/help_and_support/bloc/help_and_support_bloc.dart';
import '../screen/help_and_change_password/help_and_support/bloc/help_and_support_event.dart';
import '../screen/help_and_change_password/help_and_support/help_and_support.dart';
import '../screen/init_page.dart';
import '../screen/onboarding/onboarding_page.dart';
import '../screen/register/register_args.dart';
import '../screen/reset_password/bloc/forgot_password_bloc.dart';
import '../screen/reset_password/new_password_page.dart';
import '../screen/reset_password/reset_password_page.dart';
import '../screen/verify/verify_number_args.dart';
import '../screen/verify/verify_number_page.dart';

class Routes {
  static const String init = 'init';
  static const String onboarding = 'onboarding';
  static const String login = 'login';
  static const String register = 'register';
  static const String verifyNumber = 'verify_number';
  static const String resetPassword = 'reset_password';
  static const String newPassword = 'new_password';
  static const String dashboard = 'dashboard';
  static const String services = 'services';
  static const String history = 'history';
  static const String profile = 'profile';
  static const String poolHealth = 'pool_health';
  static const String waterTest = 'water_test';
  static const String requestService = 'request_service';
  static const String reportIssue = 'report_issue';
  static const String serviceCompany = 'service_company';
  static const String notifications = 'notifications';
  static const String approveQuote = 'approve_quote';
  static const String scheduledVisits = 'scheduled_visits';
  static const String poolCareSupport = 'pool_care_support';
  static const String servicePaused = 'service_paused';
  static const String visitDetail = 'visit_detail';
  static const String photoViewer = 'photo_viewer';
  static const String switchCompany = 'switch_company';
  static const String rateTechnician = 'rate_technician';
  static const String poolEquipment = 'pool_equipment';
  static const String addOnDetail = 'filter_deep_clean';
  static const String greenPoolRecovery = 'green_pool_recovery';
  static const String problemWithCompany = 'problem_with_company';
  static const String equipmentInspection = 'equipment_inspection';
  static const String upcomingVisit = 'upcoming_visit';
  static const String technicianProfile = 'technician_profile';
  static const String licenceInsurance = 'licence_insurance';
  static const String invoices = 'invoices';
  static const String invoiceDetail = 'invoice_detail';
  static const String howToPay = 'how_to_pay';
  static const String referAFriend = 'refer_a_friend';
  static const String paymentMethods = 'payment_methods';
  static const String myPlan = 'my_plan';
  static const String helpAndSupport = 'help_and_support';
  static const String changePassword = 'change_password';
  static const String settings = 'settings';
  static const String termsAndConditions = 'terms_and_conditions';
  static const String deleteAccount = 'delete_account';
  static const String legalAndDocuments = 'legal_and_documents';
}

Route? onGenerateRoute(RouteSettings settings) {
  Widget? page;
  switch (settings.name) {
    case Routes.init:
      page = const InitPage();
      break;
    case Routes.onboarding:
      page = const OnboardingPage();
      break;
    case Routes.login:
      page = const LoginPage();
      break;
    case Routes.register:
      var name = (settings.arguments as RegisterArgs).name;
      page = RegistrationPage(name);
      break;
    case Routes.verifyNumber:
      var args = settings.arguments as VerifyNumberArgs;
      page = VerifyNumberPage(args: args);
      break;
    case Routes.resetPassword:
      page = BlocProvider(
        create: (_) => ForgotPasswordBloc(GetIt.I.get<Interactor>()),
        child: const ResetPasswordPage(),
      );
      break;
    case Routes.newPassword:
      page = BlocProvider(
        create: (_) => ForgotPasswordBloc(GetIt.I.get<Interactor>()),
        child: const NewPasswordPage(),
      );
      break;
    case Routes.dashboard:
      final args = settings.arguments;
      if (args is Map<String, dynamic>) {
        page = DashboardPage(
          initialIndex: args['index'] ?? 0,
          initialShowSupport: args['showSupport'] ?? false,
        );
      } else if (args is int) {
        page = DashboardPage(initialIndex: args);
      } else {
        page = const DashboardPage();
      }
      break;
    case Routes.services:
      page = const ServicesPage();
      break;
    case Routes.history:
      page = const HistoryPage();
      break;
    case Routes.profile:
      page = const ProfilePage();
      break;
    case Routes.poolHealth:
      page = const PoolHealthPage();
      break;
    case Routes.waterTest:
      final args = settings.arguments;
      page = WaterTestPage(
        firstMetric: args is Map<String, dynamic>
            ? args['firstMetric'] ?? 'ph_level'
            : 'ph_level',
      );
      break;
    case Routes.requestService:
      page = const RequestServicePage();
      break;
    case Routes.reportIssue:
      page = const ReportIssuePage();
      break;
    case Routes.serviceCompany:
      page = const ServiceCompanyPage();
      break;
    case Routes.notifications:
      page = const NotificationsPage();
      break;
    case Routes.approveQuote:
      page = const ApproveQuotePage();
      break;
    case Routes.scheduledVisits:
      page = const ScheduledVisitsPage();
      break;
    case Routes.poolCareSupport:
      page = Builder(
        builder: (context) => PoolCareSupportPage(
          onBack: () => Navigator.pop(context),
        ),
      );
      break;
    case Routes.servicePaused:
      page = const ServicePausedPage();
      break;
    case Routes.visitDetail:
      final args = settings.arguments as Map<String, dynamic>;
      page = VisitDetailPage(visitData: args);
      break;
    case Routes.photoViewer:
      final args = settings.arguments as Map<String, dynamic>;
      page = PhotoViewerPage(
        photos: args['photos'] as List<Map<String, dynamic>>,
        initialIndex: args['initialIndex'] ?? 0,
      );
      break;
    case Routes.switchCompany:
      page = const SwitchCompanyPage();
      break;
    case Routes.rateTechnician:
      page = const RateTechnicianPage();
      break;
    case Routes.poolEquipment:
      page = const MyPoolEquipmentPage();
      break;
    case Routes.addOnDetail:
      final args = settings.arguments;
      final addOnId = args is Map<String, dynamic>
          ? args['addOnId']?.toString() ?? args['id']?.toString()
          : (args is String ? args : null);
      page = FilterDeepCleanPage(addOnId: addOnId);
      break;
    case Routes.greenPoolRecovery:
      final args = settings.arguments;
      final addOnId = args is Map<String, dynamic>
          ? args['addOnId']?.toString() ?? args['id']?.toString()
          : (args is String ? args : null);
      page = GreenPoolRecoveryPage(addOnId: addOnId);
      break;
    case Routes.problemWithCompany:
      final companyName = settings.arguments as String;
      page = ProblemWithCompanyPage(
        companyName: companyName
      );
      break;
    case Routes.equipmentInspection:
      final args = settings.arguments;
      final addOnId = args is Map<String, dynamic>
          ? args['addOnId']?.toString() ?? args['id']?.toString()
          : (args is String ? args : null);
      page = EquipmentInspectionPage(addOnId: addOnId);
      break;
    case Routes.upcomingVisit:
      final args = settings.arguments as Map<String, dynamic>?;
      page = UpcomingVisitPage(
        visitId: args?['visitId'] as String? ?? args?['id'] as String?,
      );
      break;
    case Routes.technicianProfile:
      final args = settings.arguments as Map<String, dynamic>?;
      page = TechnicianProfilePage(
        membershipId: args?['membershipId'] as String? ?? args?['id'] as String?,
        name: args?['name'] as String?,
        role: args?['role'] as String?,
        experience: args?['experience'] as String?,
        visitsCount: args?['visitsCount'] as String?,
        lastVisitDate: args?['lastVisitDate'] as String?,
        vehicleInfo: args?['vehicleInfo'] as String?,
        coverName: args?['coverName'] as String?,
        coverSubtitle: args?['coverSubtitle'] as String?,
        companyName: args?['companyName'] as String?,
      );
      break;
    case Routes.licenceInsurance:
      final args = settings.arguments as Map<String, dynamic>?;
      page = LicenceInsurancePage(
        licenceNumber: args?['licenceNumber'] as String?,
        licenceType: args?['licenceType'] as String?,
        companyName: args?['companyName'] as String?,
        issuedBy: args?['issuedBy'] as String?,
        expiresDate: args?['expiresDate'] as String?,
        status: args?['status'] as String?,
        generalLiability: args?['generalLiability'] as String?,
        workersComp: args?['workersComp'] as String?,
        tdlrUrl: args?['tdlrUrl'] as String?,
      );
      break;
    case Routes.invoices:
      final args = settings.arguments;
      final initialTab = args is int
          ? args
          : (args is Map<String, dynamic> ? (args['initialTabIndex'] ?? 0) : 0);
      page = InvoicesPage(initialTabIndex: initialTab);
      break;
    case Routes.invoiceDetail:
      final args = settings.arguments as Map<String, dynamic>;
      final invoiceId = args['invoiceId']?.toString() ?? args['id']?.toString() ?? '';
      page = BlocProvider(
        create: (_) => GetIt.I<InvoiceDetailBloc>()
          ..add(FetchInvoiceDetailEvent(invoiceId: invoiceId)),
        child: InvoiceDetailPage(invoice: args),
      );
      break;
    case Routes.howToPay:
      final args = settings.arguments as Map<String, dynamic>;
      page = HowToPayPage(invoice: args);
      break;
    case Routes.referAFriend:
      page = const ReferAFriendPage();
      break;
    case Routes.paymentMethods:
      page = BlocProvider(
        create: (_) => GetIt.I<PaymentMethodBloc>(),
        child: const PaymentMethodsPage(),
      );
      break;
    case Routes.myPlan:
      page = BlocProvider(
        create: (_) => GetIt.I<MyPlanBloc>()..add(const FetchMyPlanEvent()),
        child: const MyPlanPage(),
      );
      break;
    case Routes.settings:
      page = BlocProvider(
        create: (_) => GetIt.I<SettingsBloc>()..add(const FetchSettingsEvent()),
        child: const SettingsPage(),
      );
      break;
    case Routes.termsAndConditions:
      page = const TermsAndConditionsPage();
      break;
    case Routes.deleteAccount:
      page = BlocProvider(
        create: (_) => GetIt.I<DeleteAccountBloc>(),
        child: const DeleteAccountPage(),
      );
      break;
    case Routes.legalAndDocuments:
      page = BlocProvider(
        create: (_) => GetIt.I<LegalDocumentsBloc>()
          ..add(const FetchLegalDocumentsEvent()),
        child: const LegalAndDocumentsPage(),
      );
      break;
    case Routes.helpAndSupport:
      page = BlocProvider(
        create: (_) => GetIt.I.get<HelpAndSupportBloc>()
          ..add(const FetchHelpAndSupportEvent()),
        child: const HelpAndSupportPage(),
      );
      break;
    case Routes.changePassword: // --> Navigation from Customer Settings
      page = const ChangePasswordPage();
      break;
  }

  if (page != null) {
    return MaterialPageRoute(
      builder: (_) => page!,
      settings: settings,
    );
  }

  return null;
}

class NavigationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<dynamic> push(String routeName, {Object? arguments}) =>
      navigatorKey.currentState!.pushNamed(routeName, arguments: arguments);

  Future<dynamic> pushReplacement(String routeName, {Object? arguments}) =>
      navigatorKey.currentState!
          .pushReplacementNamed(routeName, arguments: arguments);

  void pop([Object? result]) => navigatorKey.currentState!.pop(result);
}
