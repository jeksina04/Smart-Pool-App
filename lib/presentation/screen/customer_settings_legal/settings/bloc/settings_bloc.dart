import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../data/data_source/remote/settings_remote_data_source.dart';
import '../../../../../domain/model/customer_model/settings_model.dart';
import '../../../../../util/uuid_util.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRemoteDataSource _settingsRemoteDataSource;

  SettingsBloc(this._settingsRemoteDataSource)
      : super(const SettingsInitialState()) {
    on<FetchSettingsEvent>(_onFetchSettings);
    on<UpdateNotificationToggleEvent>(_onUpdateToggle);
    on<UpdateProfileNameEvent>(_onUpdateName);
    on<UploadProfilePhotoEvent>(_onUploadPhoto);
    on<UpdateReportEmailsEvent>(_onUpdateReportEmails);
  }

  Future<void> _onFetchSettings(
      FetchSettingsEvent event,
      Emitter<SettingsState> emit,
      ) async {
    emit(const SettingsLoadingState());

    try {
      final profileRes = await _settingsRemoteDataSource.getProfile();
      final prefsRes =
      await _settingsRemoteDataSource.getNotificationPreferences();
      final reportRes = await _settingsRemoteDataSource.getReportEmails();

      emit(SettingsLoadedState(
        profileData: profileRes.data!,
        preferences:
        prefsRes.data?.preferences ?? NotificationPreferencesModel(),
        reportEmails: reportRes.data ?? ReportEmailsData(),
      ));
    } catch (e) {
      emit(const SettingsErrorState('Failed to load settings data.'));
    }
  }

  Future<void> _onUpdateToggle(
      UpdateNotificationToggleEvent event,
      Emitter<SettingsState> emit,
      ) async {
    final current = state;
    if (current is! SettingsLoadedState) return;

    final key = UuidUtil.generateV4();
    final optimisticPrefs =
    _updatedModel(current.preferences, event.key, event.value);

    // 1. Instantly update UI toggle state locally
    final newState = current.copyWith(preferences: optimisticPrefs);
    emit(newState);

    try {
      // 2. Send PATCH request to backend for all toggles including marketing
      final res =
      await _settingsRemoteDataSource.updateNotificationPreferences(
        changes: {event.key: event.value},
        idempotencyKey: key,
      );

      // 3. Sync server response with local state
      if (res.data?.preferences != null) {
        final serverPrefs = res.data!.preferences!;
        final mergedPrefs = serverPrefs.copyWith(
          marketing: optimisticPrefs.marketing,
        );
        emit(current.copyWith(preferences: mergedPrefs));
      }
    } catch (e) {
      // 4. Retain updated local state on response error
      emit(newState);
    }
  }

  Future<void> _onUpdateName(
      UpdateProfileNameEvent event,
      Emitter<SettingsState> emit,
      ) async {
    final current = state;
    if (current is! SettingsLoadedState) return;

    final key = UuidUtil.generateV4();

    try {
      final res = await _settingsRemoteDataSource.updateProfileName(
        firstName: event.firstName,
        lastName: event.lastName,
        idempotencyKey: key,
      );

      if (res.data != null) {
        emit(current.copyWith(profileData: res.data!));
        emit(const SettingsSuccessMessageState('Name updated successfully.'));
      }
    } catch (e) {
      emit(const SettingsSuccessMessageState('Failed to update name.'));
    }
  }

  Future<void> _onUploadPhoto(
      UploadProfilePhotoEvent event,
      Emitter<SettingsState> emit,
      ) async {
    final current = state;
    if (current is! SettingsLoadedState) return;

    final clientUuid = UuidUtil.generateV4();
    final uploadIdempotencyKey = UuidUtil.generateV4();
    final saveIdempotencyKey = UuidUtil.generateV4();

    try {
      final uploadRes = await _settingsRemoteDataSource.getAvatarUploadUrl(
        clientUuid: clientUuid,
        idempotencyKey: uploadIdempotencyKey,
      );

      final uploadUrl = uploadRes.data?.uploadUrl;
      final storageKey = uploadRes.data?.storageKey;

      if (uploadUrl == null || storageKey == null) {
        emit(const SettingsSuccessMessageState('Failed to prepare photo upload.'));
        return;
      }

      await _settingsRemoteDataSource.uploadAvatarBytes(
        uploadUrl: uploadUrl,
        bytes: event.imageBytes,
      );

      await _settingsRemoteDataSource.saveAvatarPhoto(
        storageKey: storageKey,
        idempotencyKey: saveIdempotencyKey,
      );

      final profileRes = await _settingsRemoteDataSource.getProfile();
      if (profileRes.data != null) {
        emit(current.copyWith(profileData: profileRes.data!));
        emit(const SettingsSuccessMessageState('Profile photo updated.'));
      }
    } catch (e) {
      emit(const SettingsSuccessMessageState('Failed to upload photo.'));
    }
  }

  Future<void> _onUpdateReportEmails(
      UpdateReportEmailsEvent event,
      Emitter<SettingsState> emit,
      ) async {
    final current = state;
    if (current is! SettingsLoadedState) return;

    final key = UuidUtil.generateV4();

    try {
      final res = await _settingsRemoteDataSource.updateReportEmails(
        sendReports: event.sendReports,
        extraEmails: event.extraEmails,
        idempotencyKey: key,
      );

      if (res.data != null) {
        emit(current.copyWith(reportEmails: res.data!));
        emit(const SettingsSuccessMessageState('Report emails updated.'));
      }
    } catch (e) {
      emit(const SettingsSuccessMessageState('Failed to update report emails.'));
    }
  }

  NotificationPreferencesModel _updatedModel(
      NotificationPreferencesModel current,
      String key,
      bool value,
      ) {
    switch (key) {
      case 'visitReminders':
        return current.copyWith(visitReminders: value);
      case 'technicianOnTheWay':
        return current.copyWith(technicianOnTheWay: value);
      case 'invoicesAndPayments':
        return current.copyWith(invoicesAndPayments: value);
      case 'visitReports':
        return current.copyWith(visitReports: value);
      case 'marketing':
        return current.copyWith(marketing: value);
      default:
        return current;
    }
  }
}