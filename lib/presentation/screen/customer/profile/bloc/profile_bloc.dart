import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/profile/bloc/profile_state.dart';
import 'package:get_it/get_it.dart';

import '../../../../../data/storage/storage.dart';
import '../../../../../domain/model/customer_model/customer_invoices_model.dart';
import '../../../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../../../domain/use_case/customer/dashboard/get_notifications_use_case.dart';
import '../../../../../domain/use_case/customer/profile/get_customer_invoices_use_case.dart';
import '../../../../../domain/use_case/customer/profile/get_customer_plan_use_case.dart';
import '../../../../../domain/use_case/customer/profile/get_customer_profile_use_case.dart';
import '../../../../../domain/use_case/customer/profile/logout_user_use_case.dart';
import 'profile_event.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetCustomerProfileUseCase _getCustomerProfileUseCase;
  final GetCustomerPlanUseCase _getCustomerPlanUseCase;
  final GetCustomerInvoicesUseCase _getCustomerInvoicesUseCase;
  final GetNotificationsUseCase _getNotificationsUseCase;
  final LogoutUserUseCase _logoutUserUseCase;

  ProfileBloc(
      this._getCustomerProfileUseCase,
      this._getCustomerPlanUseCase,
      this._getCustomerInvoicesUseCase,
      this._getNotificationsUseCase,
      this._logoutUserUseCase,
      ) : super(const ProfileInitialState()) {
    on<FetchProfileDataEvent>((event, emit) async {
      emit(const ProfileLoadingState());

      final profileRes = await _getCustomerProfileUseCase();

      if (profileRes.isFailure) {
        emit(ProfileErrorState(profileRes.failureOrNull?.message ?? 'Failed to load profile.'));
        return;
      }

      CustomerPlanData? planData;
      CustomerInvoicesData? invoicesData;
      int unreadCount = 0;

      try {
        final planRes = await _getCustomerPlanUseCase();
        planData = planRes.dataOrNull?.data;
      } catch (_) {}

      try {
        final invoicesRes = await _getCustomerInvoicesUseCase();
        invoicesData = invoicesRes.dataOrNull?.data;
      } catch (_) {}

      try {
        final notifRes = await _getNotificationsUseCase(limit: 50);
        unreadCount = notifRes.dataOrNull?.data?.unreadCount ?? 0;
      } catch (_) {}

      final overview = ProfileOverviewData(
        profileData: profileRes.dataOrNull?.data,
        planData: planData,
        invoicesData: invoicesData,
        unreadNotificationsCount: unreadCount,
      );

      emit(ProfileLoadedState(overview));
    });

    on<LogoutUserEvent>((event, emit) async {
      emit(const ProfileLoadingState());
      final storage = GetIt.I.get<StorageService>();
      final refreshToken = storage.refreshToken;

      try {
        await _logoutUserUseCase(refreshToken: refreshToken);
      } catch (_) {}

      storage.authToken = '';
      storage.refreshToken = '';

      emit(const LogoutSuccessState());
    });
  }
}