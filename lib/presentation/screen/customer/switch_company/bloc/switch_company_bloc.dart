import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/switch_company/bloc/switch_company_state.dart';
import 'package:get_it/get_it.dart';

import '../../../../../data/storage/storage.dart';
import '../../../../../domain/interactor/interactor.dart';
import '../../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../../domain/model/customer_model/switch_company_model.dart';
import '../../../../../domain/use_case/customer/dashboard/get_customer_companies_use_case.dart';
import '../../../../../domain/use_case/customer/switch_company/switch_company_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'switch_company_event.dart';

class SwitchCompanyBloc extends Bloc<SwitchCompanyEvent, SwitchCompanyState> {
  final GetCustomerCompaniesUseCase _getCompaniesUseCase;
  final SwitchCompanyUseCase _switchCompanyUseCase;

  SwitchCompanyBloc(
      this._getCompaniesUseCase,
      this._switchCompanyUseCase,
      ) : super(const SwitchCompanyInitialState()) {
    on<FetchCompaniesEvent>((event, emit) async {
      emit(const SwitchCompanyLoadingState());
      final result = await _getCompaniesUseCase();

      result.fold(
        onFailure: (failure) => emit(SwitchCompanyErrorState(failure.message)),
        onSuccess: (data) => emit(CustomerCompaniesLoadedState(data)),
      );
    });

    on<SwitchCompanySubmitEvent>((event, emit) async {
      emit(const SwitchCompanyLoadingState());

      final result = await _switchCompanyUseCase(
        companyId: event.companyId,
        idempotencyKey: event.idempotencyKey,
      );

      result.fold(
        onFailure: (failure) => emit(SwitchCompanyErrorState(failure.message)),
        onSuccess: (res) {
          if (res.data?.accessToken != null && res.data!.accessToken!.isNotEmpty) {
            final storage = GetIt.I.get<StorageService>();
            storage.authToken = res.data!.accessToken!;
            if (res.data?.activeCompany?.id != null) {
              storage.customerCompanyId = res.data!.activeCompany!.id!;
            }
          }
          emit(CompanySwitchedState(res));
        },
      );
    });
  }
}

/*class CompanySwitchedState extends UiState {
  final SwitchCompanyResModel response;
  const CompanySwitchedState(this.response);
}

class SwitchCompanyBloc extends Bloc<SwitchCompanyEvent, UiState> {
  final GetCustomerCompaniesUseCase _getCompaniesUseCase;
  final SwitchCompanyUseCase _switchCompanyUseCase;

  SwitchCompanyBloc(
      this._getCompaniesUseCase,
      this._switchCompanyUseCase,
      ) : super(const IdleState()) {
    on<FetchCompaniesEvent>((event, emit) async {
      emit(const LoadingState());
      final result = await _getCompaniesUseCase();

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<CustomerCompanyResModel>(data)),
      );
    });

    on<SwitchCompanySubmitEvent>((event, emit) async {
      emit(const LoadingState());
      final result = await _switchCompanyUseCase(
        companyId: event.companyId,
        idempotencyKey: event.idempotencyKey,
      );

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (res) {
          if (res.data?.accessToken != null && res.data!.accessToken!.isNotEmpty) {
            final storage = GetIt.I.get<StorageService>();
            storage.authToken = res.data!.accessToken!;
            if (res.data?.activeCompany?.id != null) {
              storage.customerCompanyId = res.data!.activeCompany!.id!;
            }
          }
          emit(CompanySwitchedState(res));
        },
      );
    });
  }
}*/