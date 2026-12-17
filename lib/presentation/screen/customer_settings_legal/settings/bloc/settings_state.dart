import '../../../../../domain/model/customer_model/customer_profile_model.dart';
import '../../../../../domain/model/customer_model/settings_model.dart';

abstract class SettingsState {
  const SettingsState();
}

class SettingsInitialState extends SettingsState {
  const SettingsInitialState();
}

class SettingsLoadingState extends SettingsState {
  const SettingsLoadingState();
}

class SettingsLoadedState extends SettingsState {
  final CustomerProfileData profileData;
  final NotificationPreferencesModel preferences;
  final ReportEmailsData reportEmails;

  const SettingsLoadedState({
    required this.profileData,
    required this.preferences,
    required this.reportEmails,
  });

  SettingsLoadedState copyWith({
    CustomerProfileData? profileData,
    NotificationPreferencesModel? preferences,
    ReportEmailsData? reportEmails,
  }) {
    return SettingsLoadedState(
      profileData: profileData ?? this.profileData,
      preferences: preferences ?? this.preferences,
      reportEmails: reportEmails ?? this.reportEmails,
    );
  }
}

class SettingsErrorState extends SettingsState {
  final String message;
  const SettingsErrorState(this.message);
}

class SettingsSuccessMessageState extends SettingsState {
  final String message;
  const SettingsSuccessMessageState(this.message);
}