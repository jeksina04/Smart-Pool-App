import '../../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../../domain/model/customer_model/switch_company_model.dart';

sealed class SwitchCompanyState {
  const SwitchCompanyState();
}

class SwitchCompanyInitialState extends SwitchCompanyState {
  const SwitchCompanyInitialState();
}

class SwitchCompanyLoadingState extends SwitchCompanyState {
  const SwitchCompanyLoadingState();
}

class CustomerCompaniesLoadedState extends SwitchCompanyState {
  final CustomerCompanyResModel response;
  const CustomerCompaniesLoadedState(this.response);
}

class CompanySwitchedState extends SwitchCompanyState {
  final SwitchCompanyResModel response;
  const CompanySwitchedState(this.response);
}

class SwitchCompanyErrorState extends SwitchCompanyState {
  final String message;
  const SwitchCompanyErrorState(this.message);
}