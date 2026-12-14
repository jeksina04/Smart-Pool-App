import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../data/storage/storage.dart';
import '../../../../../domain/model/customer_model/customer_home_model.dart';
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

    final result = await _getCustomerHomeUseCase();

    await result.fold(
      onFailure: (failure) async => emit(CustomerHomeErrorState(failure.message)),
      onSuccess: (res) async {
        final homeData = res.data;
        if (homeData != null) {
          if (homeData.pools != null && homeData.pools!.isNotEmpty) {
            GetIt.I.get<StorageService>().customerPoolId = homeData.pools!.first.id ?? "";
          }
          if (homeData.company?.id != null) {
            GetIt.I.get<StorageService>().customerCompanyId = homeData.company!.id!;
          }
        }

        final notifRes = await _getNotificationsUseCase(limit: 50);
        final companiesRes = await _getCompaniesUseCase();

        emit(CustomerHomeLoadedState(
          res,
          unreadCount: notifRes.dataOrNull?.data?.unreadCount ?? 0,
          canSwitchCompany: companiesRes.dataOrNull?.data?.canSwitchCompany ?? false,
        ));
      },
    );
  }
}

/*import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../data/storage/storage.dart';
import '../../../../../domain/model/customer_model/customer_home_model.dart';
import '../../../../../domain/use_case/customer/dashboard/get_customer_companies_use_case.dart';
import '../../../../../domain/use_case/customer/dashboard/get_customer_home_use_case.dart';
import '../../../../../domain/use_case/customer/dashboard/get_notifications_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'customer_home_event.dart';

class CustomerHomeLoadedState extends UiState {
  final CustomerHomeResModel home;
  final int unreadCount;
  final bool canSwitchCompany;

  const CustomerHomeLoadedState({
    required this.home,
    this.unreadCount = 0,
    this.canSwitchCompany = false,
  });

  CustomerHomeLoadedState copyWith({
    CustomerHomeResModel? home,
    int? unreadCount,
    bool? canSwitchCompany,
  }) {
    return CustomerHomeLoadedState(
      home: home ?? this.home,
      unreadCount: unreadCount ?? this.unreadCount,
      canSwitchCompany: canSwitchCompany ?? this.canSwitchCompany,
    );
  }
}

class CustomerHomeBloc extends Bloc<CustomerHomeEvent, UiState> {
  final GetCustomerHomeUseCase _getCustomerHomeUseCase;
  final GetNotificationsUseCase _getNotificationsUseCase;
  final GetCustomerCompaniesUseCase _getCompaniesUseCase;

  CustomerHomeBloc(
      this._getCustomerHomeUseCase,
      this._getNotificationsUseCase,
      this._getCompaniesUseCase,
      ) : super(const IdleState()) {
    on<FetchCustomerHomeEvent>(_onFetchCustomerHome);
    on<RefreshDashboardHeaderEvent>(_onRefreshHeader);
  }

  Future<void> _onFetchCustomerHome(
      FetchCustomerHomeEvent event,
      Emitter<UiState> emit,
      ) async {
    emit(const LoadingState());

    final result = await _getCustomerHomeUseCase();

    await result.fold(
      onFailure: (failure) async => emit(ErrorState(failure.message)),
      onSuccess: (res) async {
        final homeData = res.data;
        if (homeData != null) {
          if (homeData.pools != null && homeData.pools!.isNotEmpty) {
            GetIt.I.get<StorageService>().customerPoolId = homeData.pools!.first.id ?? '';
          }
          if (homeData.company?.id != null) {
            GetIt.I.get<StorageService>().customerCompanyId = homeData.company!.id!;
          }
        }

        final notifRes = await _getNotificationsUseCase(limit: 50);
        final companiesRes = await _getCompaniesUseCase();

        emit(CustomerHomeLoadedState(
          home: res,
          unreadCount: notifRes.dataOrNull?.data?.unreadCount ?? 0,
          canSwitchCompany: companiesRes.dataOrNull?.data?.canSwitchCompany ?? false,
        ));
      },
    );
  }

  Future<void> _onRefreshHeader(
      RefreshDashboardHeaderEvent event,
      Emitter<UiState> emit,
      ) async {
    final current = state;
    if (current is! CustomerHomeLoadedState) return;

    final notifRes = await _getNotificationsUseCase(limit: 50);
    final companiesRes = await _getCompaniesUseCase();

    emit(current.copyWith(
      unreadCount: notifRes.dataOrNull?.data?.unreadCount ?? current.unreadCount,
      canSwitchCompany: companiesRes.dataOrNull?.data?.canSwitchCompany ?? current.canSwitchCompany,
    ));
  }
}

/*class CustomerHomeBloc extends Bloc<CustomerHomeEvent, UiState> {
  final Interactor _interactor;

  CustomerHomeBloc(this._interactor) : super(const IdleState()) {
    on<FetchCustomerHomeEvent>(_onFetchCustomerHome);
  }

  Future<void> _onFetchCustomerHome(
      FetchCustomerHomeEvent event,
      Emitter<UiState> emit,
      ) async {
    emit(const LoadingState());

    try {
      final result = await _interactor.getCustomerHome.invoke();

      result.fold(
        onFailure: (failure) {
          emit(ErrorState(failure.message));
        },
        onSuccess: (res) {
          // Extract data wrapper payload
          final homeData = res.data;

          if (homeData != null) {
            // Persist customer pool ID
            if (homeData.pools != null && homeData.pools!.isNotEmpty) {
              GetIt.I.get<StorageService>().customerPoolId =
                  homeData.pools!.first.id ?? "";
            }

            // Persist customer company ID
            if (homeData.company?.id != null) {
              GetIt.I.get<StorageService>().customerCompanyId =
              homeData.company!.id!;
            }
          }

          // Emit success state
          emit(SuccessState<CustomerHomeResModel>(res));
        },
      );
    } catch (e) {
      emit(const ErrorState('Failed to load home data.'));
    }
  }
}*/*/