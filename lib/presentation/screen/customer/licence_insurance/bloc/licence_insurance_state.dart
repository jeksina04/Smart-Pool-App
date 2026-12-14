import '../../../../../domain/model/customer_model/customer_licence_model.dart';

sealed class LicenceInsuranceState {
  const LicenceInsuranceState();
}

class LicenceInsuranceInitialState extends LicenceInsuranceState {
  const LicenceInsuranceInitialState();
}

class LicenceInsuranceLoadingState extends LicenceInsuranceState {
  const LicenceInsuranceLoadingState();
}

class LicenceInsuranceLoadedState extends LicenceInsuranceState {
  final CustomerLicenceResModel response;
  const LicenceInsuranceLoadedState(this.response);
}

class LicenceInsuranceErrorState extends LicenceInsuranceState {
  final String message;
  const LicenceInsuranceErrorState(this.message);
}