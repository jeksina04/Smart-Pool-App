import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer_billing/payment_methods/bloc/payment_methods_event.dart';
import 'package:flutter_skeleton/presentation/screen/customer_billing/payment_methods/bloc/payment_methods_state.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../domain/model/customer_model/payment_methods_model.dart';
import '../../../../../domain/use_case/customer_billing/payment_method/add_payment_metod_use_case.dart';
import '../../../../../domain/use_case/customer_billing/payment_method/get_payment_method_use_case.dart';
import '../../../../../domain/use_case/customer_billing/payment_method/remove_payment_method_use_case.dart';
import '../../../../../domain/use_case/customer_billing/payment_method/update_payment_method_use_case.dart';

class PaymentMethodBloc
    extends Bloc<PaymentMethodEvent, PaymentMethodState> {

  final GetPaymentMethodsUseCase _getPaymentMethods;
  final AddPaymentMethodUseCase _addPaymentMethod;
  final UpdatePaymentMethodUseCase _updatePaymentMethod;
  final RemovePaymentMethodUseCase _removePaymentMethod;

  PaymentMethodBloc(
      this._getPaymentMethods,
      this._addPaymentMethod,
      this._updatePaymentMethod,
      this._removePaymentMethod,
      ) : super(const PaymentMethodInitialState()) {

    on<FetchPaymentMethodsEvent>(_onFetch);
    on<AddPaymentMethodEvent>(_onAdd);
    on<UpdatePaymentMethodEvent>(_onUpdate);
    on<RemovePaymentMethodEvent>(_onRemove);
  }

  PaymentMethodLoadedState? get _current =>
      state is PaymentMethodLoadedState
          ? state as PaymentMethodLoadedState
          : null;

  Future<void> _onFetch(
      FetchPaymentMethodsEvent event,
      Emitter<PaymentMethodState> emit,
      ) async {
    emit(const PaymentMethodLoadingState());

    final result = await _getPaymentMethods();

    result.fold(
      onFailure: (failure) {
        emit(PaymentMethodErrorState(failure.message));
      },
      onSuccess: (response) {
        final data = response.data;

        emit(
          PaymentMethodLoadedState(
            paymentMethods: data?.paymentMethods ?? [],
            autoPayEnabled: data?.autoPayEnabled ?? false,
          ),
        );
      },
    );
  }

  Future<void> _onAdd(
      AddPaymentMethodEvent event,
      Emitter<PaymentMethodState> emit,
      ) async {
    final previous = _current;

    if (previous == null) {
      emit(const PaymentMethodLoadingState());
    } else {
      emit(previous.copyWith(isUpdating: true));
    }

    final result = await _addPaymentMethod(
      paymentMethodToken: event.paymentMethodToken,
      isDefault: event.isDefault,
      idempotencyKey: event.idempotencyKey,
    );

    result.fold(
      onFailure: (failure) {
        _emitFailure(
          emit,
          failure,
          previous,
        );
      },
      onSuccess: (response) {
        final newMethod = response.data?.paymentMethod;

        if (newMethod == null || newMethod.id == null) {
          _emitFailure(
            emit,
            const UnknownFailure(
                'The saved payment method was not returned.',
            ),
            previous,
          );
          return;
        }

        final methods = [
          ...(previous?.paymentMethods ?? [])
              .where((method) => method.id != newMethod.id)
              .map((method) => _copyMethod(
            method,
            isDefault: newMethod.isDefault
                ? false
                : method.isDefault,
          )),
          newMethod,
        ];

        emit(
          PaymentMethodLoadedState(
            paymentMethods: methods,
            autoPayEnabled:
            response.data?.autoPayEnabled ??
                previous?.autoPayEnabled ??
                false,
          ),
        );
      },
    );
  }

  Future<void> _onUpdate(
      UpdatePaymentMethodEvent event,
      Emitter<PaymentMethodState> emit,
      ) async {
    final previous = _current;

    if (previous == null) return;

    emit(previous.copyWith(isUpdating: true));

    final result = await _updatePaymentMethod(
      paymentMethodId: event.paymentMethodId,
      isDefault: event.isDefault,
      autoPayEnabled: event.autoPayEnabled,
      idempotencyKey: event.idempotencyKey,
    );

    result.fold(
      onFailure: (failure) {
        _emitFailure(emit, failure, previous);
      },
      onSuccess: (response) {
        final data = response.data;

        emit(
          PaymentMethodLoadedState(
            paymentMethods: data?.paymentMethods ?? [],
            autoPayEnabled:
            data?.autoPayEnabled ?? previous.autoPayEnabled,
          ),
        );
      },
    );
  }

  Future<void> _onRemove(
      RemovePaymentMethodEvent event,
      Emitter<PaymentMethodState> emit,
      ) async {
    final previous = _current;

    if (previous == null) return;

    emit(previous.copyWith(isUpdating: true));

    final result = await _removePaymentMethod(
      paymentMethodId: event.paymentMethodId,
      idempotencyKey: event.idempotencyKey,
    );

    result.fold(
      onFailure: (failure) {
        _emitFailure(emit, failure, previous);
      },
      onSuccess: (response) {
        emit(
          PaymentMethodLoadedState(
            paymentMethods: response.data?.paymentMethods ?? [],
            autoPayEnabled:
            response.data?.autoPayEnabled ??
                previous.autoPayEnabled,
          ),
        );
      },
    );
  }

  void _emitFailure(
      Emitter<PaymentMethodState> emit,
      Failure failure,
      PaymentMethodLoadedState? previous,
      ) {
    if (failure is PaymentMethodsUnavailableFailure) {
      emit(
        PaymentMethodLoadedState(
          paymentMethods: previous?.paymentMethods ?? [],
          autoPayEnabled: previous?.autoPayEnabled ?? false,
          offlinePaymentsOnly: true,
          message: failure.message,
        ),
      );
      return;
    }

    if (previous != null) {
      emit(
        previous.copyWith(
          isUpdating: false,
          message: failure.message,
        ),
      );
      return;
    }

    emit(PaymentMethodErrorState(failure.message));
  }

  PaymentMethodModel _copyMethod(
      PaymentMethodModel method, {
        required bool isDefault,
      }) {
    return PaymentMethodModel(
      id: method.id,
      type: method.type,
      brand: method.brand,
      last4: method.last4,
      expMonth: method.expMonth,
      expYear: method.expYear,
      isDefault: isDefault,
      autoPayEnabled: method.autoPayEnabled,
    );
  }
}