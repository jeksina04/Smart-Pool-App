import 'package:get_it/get_it.dart';

import '../../data/data_source/remote/add_ons_remote_data_source.dart';
import '../../data/data_source/remote/dashboard_remote_data_source.dart';
import '../../data/data_source/remote/my_plan_remote_data_source.dart';
import '../../data/data_source/remote/pay_invoice_remote_data_source.dart';
import '../../data/data_source/remote/payment_methods_remote_data_source.dart';
import '../../data/data_source/remote/profile_remote_data_source.dart';
import '../../data/data_source/remote/quotes_remote_data_source.dart';
import '../../data/data_source/remote/settings_remote_data_source.dart';
import '../../data/data_source/remote/support_remote_data_source.dart';
import '../../data/data_source/remote/visits_remote_data_source.dart';
import '../../data/repository_impl/customer_billing_repository_impl.dart';
import '../../data/repository_impl/customer_repo_adapter.dart';
import '../../domain/repo/customer_billing_repo/customer_billing_repo.dart';
import '../../data/repository_impl/dashboard_repository_impl.dart';
import '../../data/repository_impl/pool_health_repository_impl.dart';
import '../../data/repository_impl/visits_repository_impl.dart';
import '../../data/repository_impl/support_repository_impl.dart';
import '../../data/repository_impl/profile_repository_impl.dart';
import '../../data/repository_impl/add_ons_repository_impl.dart';
import '../../data/repository_impl/quotes_repository_impl.dart';
import '../../data/repository_impl/legal_repository_impl.dart';
import '../../data/repository_impl/service_requests_repository_impl.dart';
import '../../domain/repo/customer_repo/customer_repo.dart';
import '../../domain/repo/customer_repo/dashboard_repo.dart';
import '../../domain/repo/customer_repo/pool_health_repo.dart';
import '../../domain/repo/customer_repo/visits_repo.dart';
import '../../domain/repo/customer_repo/service_requests_repo.dart';
import '../../domain/repo/customer_repo/add_ons_repo.dart';
import '../../domain/repo/customer_repo/quotes_repo.dart';
import '../../domain/repo/customer_repo/support_repo.dart';
import '../../domain/repo/customer_repo/profile_repo.dart';
import '../../domain/repo/customer_repo/legal_repo.dart';

extension RepositoriesDi on GetIt {
  void registerRepositories() {
    registerLazySingleton<DashboardRemoteDataSource>(() => DashboardRemoteDataSourceImpl());
    registerLazySingleton<VisitsRemoteDataSource>(() => VisitsRemoteDataSourceImpl());
    registerLazySingleton<QuotesRemoteDataSource>(() => QuotesRemoteDataSourceImpl());
    registerLazySingleton<SupportRemoteDataSource>(() => SupportRemoteDataSourceImpl());
    registerLazySingleton<ProfileRemoteDataSource>(() => ProfileRemoteDataSourceImpl());
    registerLazySingleton<AddOnsRemoteDataSource>(() => AddOnsRemoteDataSourceImpl());
    registerLazySingleton<MyPlanRemoteDataSource>(() => MyPlanRemoteDataSourceImpl());

    registerLazySingleton<CustomerRepo>(
          () => CustomerRepoAdapter(
        dashboardRepo: get<DashboardRepo>(),
        poolHealthRepo: get<PoolHealthRepo>(),
        visitsRepo: get<VisitsRepo>(),
        serviceRequestsRepo: get<ServiceRequestsRepo>(),
        addOnsRepo: get<AddOnsRepo>(),
        quotesRepo: get<QuotesRepo>(),
        supportRepo: get<SupportRepo>(),
        profileRepo: get<ProfileRepo>(),
        legalRepo: get<LegalRepo>(),
      ),
    );
    registerLazySingleton<CustomerBillingRemoteDataSource>(
          () => CustomerBillingRemoteDataSourceImpl(),
    );
    registerLazySingleton<PayInvoiceRemoteDataSource>(
          () => PayInvoiceRemoteDataSourceImpl(),
    );
    registerLazySingleton<DashboardRepo>(
          () => DashboardRepositoryImpl(
        dashboardDS: get<DashboardRemoteDataSource>(),
        profileDS: get<ProfileRemoteDataSource>(),
      ),
    );

    registerLazySingleton<PoolHealthRepo>(
          () => PoolHealthRepositoryImpl(get<DashboardRemoteDataSource>()),
    );

    registerLazySingleton<VisitsRepo>(
          () => VisitsRepositoryImpl(
        visitsDS: get<VisitsRemoteDataSource>(),
        profileDS: get<ProfileRemoteDataSource>(),
      ),
    );

    registerLazySingleton<ServiceRequestsRepo>(
          () => ServiceRequestsRepositoryImpl(
        visitsDS: get<VisitsRemoteDataSource>(),
        addOnsDS: get<AddOnsRemoteDataSource>(),
      ),
    );

    registerLazySingleton<AddOnsRepo>(
          () => AddOnsRepositoryImpl(get<AddOnsRemoteDataSource>()),
    );

    registerLazySingleton<QuotesRepo>(
          () => QuotesRepositoryImpl(get<QuotesRemoteDataSource>()),
    );

    registerLazySingleton<SupportRepo>(
          () => SupportRepositoryImpl(get<SupportRemoteDataSource>()),
    );

    registerLazySingleton<ProfileRepo>(
          () => ProfileRepositoryImpl(
        profileDS: get<ProfileRemoteDataSource>(),
        visitsDS: get<VisitsRemoteDataSource>(),
      ),
    );

    registerLazySingleton<LegalRepo>(
          () => LegalRepositoryImpl(get<ProfileRemoteDataSource>()),
    );
    registerLazySingleton<CustomerBillingRepo>(
          () => CustomerBillingRepositoryImpl(
        remoteDataSource: get<CustomerBillingRemoteDataSource>(),
        payInvoiceRemoteDataSource: get<PayInvoiceRemoteDataSource>(),
        myPlanRemoteDataSource: get<MyPlanRemoteDataSource>(),
      ),
    );
    registerLazySingleton<SettingsRemoteDataSource>(() => SettingsRemoteDataSourceImpl());
  }
}