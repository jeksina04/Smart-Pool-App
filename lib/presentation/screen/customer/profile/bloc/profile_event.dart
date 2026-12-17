abstract class ProfileEvent {
  const ProfileEvent();
}

class FetchProfileDataEvent extends ProfileEvent {
  const FetchProfileDataEvent();
}

class LogoutUserEvent extends ProfileEvent {
  const LogoutUserEvent();
}