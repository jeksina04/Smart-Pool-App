abstract class SettingsEvent {
  const SettingsEvent();
}

class FetchSettingsEvent extends SettingsEvent {
  const FetchSettingsEvent();
}

class UpdateNotificationToggleEvent extends SettingsEvent {
  final String key;
  final bool value;
  const UpdateNotificationToggleEvent({required this.key, required this.value});
}

class UpdateProfileNameEvent extends SettingsEvent {
  final String firstName;
  final String lastName;
  const UpdateProfileNameEvent({required this.firstName, required this.lastName});
}

class UploadProfilePhotoEvent extends SettingsEvent {
  final List<int> imageBytes;
  const UploadProfilePhotoEvent({required this.imageBytes});
}

class UpdateReportEmailsEvent extends SettingsEvent {
  final bool sendReports;
  final List<String> extraEmails;
  const UpdateReportEmailsEvent({required this.sendReports, required this.extraEmails});
}