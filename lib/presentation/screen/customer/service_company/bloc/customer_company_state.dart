import '../../../../../domain/model/customer_model/customer_company_model.dart';

sealed class CustomerCompanyState {
  const CustomerCompanyState();
}

class CustomerCompanyInitialState extends CustomerCompanyState {
  const CustomerCompanyInitialState();
}

class CustomerCompanyLoadingState extends CustomerCompanyState {
  const CustomerCompanyLoadingState();
}

class CustomerCompanyLoadedState extends CustomerCompanyState {
  final CustomerCompanyResModel response;
  const CustomerCompanyLoadedState(this.response);
}

class CustomerCompanyErrorState extends CustomerCompanyState {
  final String message;
  const CustomerCompanyErrorState(this.message);
}