import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer/company/get_customer_licence_use_case.dart';
import 'licence_insurance_event.dart';
import 'licence_insurance_state.dart';

class LicenceInsuranceBloc extends Bloc<LicenceInsuranceEvent, LicenceInsuranceState> {
  final GetCustomerLicenceUseCase _getCustomerLicenceUseCase;

  LicenceInsuranceBloc(this._getCustomerLicenceUseCase) : super(const LicenceInsuranceInitialState()) {
    on<FetchLicenceInsuranceEvent>((event, emit) async {
      emit(const LicenceInsuranceLoadingState());

      final result = await _getCustomerLicenceUseCase();

      result.fold(
        onFailure: (failure) => emit(LicenceInsuranceErrorState(failure.message)),
        onSuccess: (data) => emit(LicenceInsuranceLoadedState(data)),
      );
    });
  }
}