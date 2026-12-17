import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../core/error/result.dart';
import '../../../../../data/storage/storage.dart';
import '../../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../../domain/model/customer_model/customer_home_model.dart';
import '../../../../../domain/model/customer_model/customer_notification_model.dart';
import '../../../../../domain/use_case/customer/dashboard/get_customer_companies_use_case.dart';
import '../../../../../domain/use_case/customer/dashboard/get_customer_home_use_case.dart';
import '../../../../../domain/use_case/customer/dashboard/get_notifications_use_case.dart';
import 'customer_home_event.dart';
import 'customer_home_state.dart';

class CustomerHomeBloc extends Bloc<CustomerHomeEvent, CustomerHomeState> {
  final GetCustomerHomeUseCase _getCustomerHomeUseCase;
  final GetNotificationsUseCase _getNotificationsUseCase;
  final GetCustomerCompaniesUseCase _getCompaniesUseCase;

  CustomerHomeBloc(
      this._getCustomerHomeUseCase,
      this._getNotificationsUseCase,
      this._getCompaniesUseCase,
      ) : super(const CustomerHomeInitialState()) {
    on<FetchCustomerHomeEvent>(_onFetchCustomerHome);
  }

  Future<void> _onFetchCustomerHome(
      FetchCustomerHomeEvent event,
      Emitter<CustomerHomeState> emit,
      ) async {
    emit(const CustomerHomeLoadingState());

    final results = await Future.wait([
      _getCustomerHomeUseCase(),
      _getNotificationsUseCase(limit: 50),
      _getCompaniesUseCase(),
    ]);

    final homeResult = results[0] as Result<CustomerHomeResModel>;
    final notifResult = results[1] as Result<NotificationResModel>;
    final companiesResult = results[2] as Result<CustomerCompanyResModel>;

    homeResult.fold(
      onFailure: (failure) => emit(CustomerHomeErrorState(failure.message)),
      onSuccess: (res) {
        final homeData = res.data;
        if (homeData != null) {
          if (homeData.pools != null && homeData.pools!.isNotEmpty) {
            GetIt.I.get<StorageService>().customerPoolId = homeData.pools!.first.id ?? "";
          }
          if (homeData.company?.id != null) {
            GetIt.I.get<StorageService>().customerCompanyId = homeData.company!.id!;
          }
        }

        emit(CustomerHomeLoadedState(
          res,
          unreadCount: notifResult.dataOrNull?.data?.unreadCount ?? 0,
          canSwitchCompany: companiesResult.dataOrNull?.data?.canSwitchCompany ?? false,
        ));
      },
    );
  }
}