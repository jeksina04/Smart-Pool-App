import 'dashboard_repo.dart';
import 'pool_health_repo.dart';
import 'visits_repo.dart';
import 'service_requests_repo.dart';
import 'add_ons_repo.dart';
import 'quotes_repo.dart';
import 'support_repo.dart';
import 'profile_repo.dart';
import 'legal_repo.dart';

abstract class CustomerRepo implements
    DashboardRepo,
    PoolHealthRepo,
    VisitsRepo,
    ServiceRequestsRepo,
    AddOnsRepo,
    QuotesRepo,
    SupportRepo,
    ProfileRepo,
    LegalRepo {}