import '../../../../../domain/model/customer_model/customer_invoices_model.dart';
import '../../../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../../../domain/model/customer_model/customer_profile_model.dart';

class ProfileOverviewData {
  final CustomerProfileData? profileData;
  final CustomerPlanData? planData;
  final CustomerInvoicesData? invoicesData;
  final int unreadNotificationsCount;

  ProfileOverviewData({
    this.profileData,
    this.planData,
    this.invoicesData,
    this.unreadNotificationsCount = 0,
  });
}

sealed class ProfileState {
  const ProfileState();
}

class ProfileInitialState extends ProfileState {
  const ProfileInitialState();
}

class ProfileLoadingState extends ProfileState {
  const ProfileLoadingState();
}

class ProfileLoadedState extends ProfileState {
  final ProfileOverviewData overview;
  const ProfileLoadedState(this.overview);
}

class LogoutSuccessState extends ProfileState {
  const LogoutSuccessState();
}

class ProfileErrorState extends ProfileState {
  final String message;
  const ProfileErrorState(this.message);
}