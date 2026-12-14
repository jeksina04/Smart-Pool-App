import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../../domain/use_case/customer/dashboard/get_customer_companies_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'customer_company_event.dart';
import 'customer_company_state.dart';

class CustomerCompanyBloc extends Bloc<CustomerCompanyEvent, CustomerCompanyState> {
  final GetCustomerCompaniesUseCase _getCustomerCompaniesUseCase;

  CustomerCompanyBloc(this._getCustomerCompaniesUseCase) : super(const CustomerCompanyInitialState()) {
    on<FetchCustomerCompaniesEvent>((event, emit) async {
      emit(const CustomerCompanyLoadingState());

      final result = await _getCustomerCompaniesUseCase();

      result.fold(
        onFailure: (failure) => emit(CustomerCompanyErrorState(failure.message)),
        onSuccess: (data) => emit(CustomerCompanyLoadedState(data)),
      );
    });
  }
}

/*class CustomerCompanyBloc extends Bloc<CustomerCompanyEvent, UiState> {
  final GetCustomerCompaniesUseCase _getCustomerCompaniesUseCase;

  CustomerCompanyBloc(this._getCustomerCompaniesUseCase) : super(const IdleState()) {
    on<FetchCustomerCompaniesEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _getCustomerCompaniesUseCase();

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<CustomerCompanyResModel>(data)),
      );
    });
  }
}*/