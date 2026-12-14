import '../../../../../domain/model/customer_model/technician_profile_model.dart';

sealed class TechnicianProfileState {
  const TechnicianProfileState();
}

class TechnicianProfileInitialState extends TechnicianProfileState {
  const TechnicianProfileInitialState();
}

class TechnicianProfileLoadingState extends TechnicianProfileState {
  const TechnicianProfileLoadingState();
}

class TechnicianProfileLoadedState extends TechnicianProfileState {
  final TechnicianProfileResModel response;
  const TechnicianProfileLoadedState(this.response);
}

class TechnicianProfileErrorState extends TechnicianProfileState {
  final String message;
  const TechnicianProfileErrorState(this.message);
}