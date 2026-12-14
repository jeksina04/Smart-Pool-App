import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../domain/interactor/interactor.dart';
import '../../../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../../../domain/use_case/customer/add_ons/quote_add_on_use_case.dart';
import '../../../../../domain/use_case/customer/add_ons/submit_add_on_order_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'add_on_checkout_event.dart';
import 'add_on_checkout_state.dart';

class AddOnCheckoutBloc extends Bloc<AddOnCheckoutEvent, AddOnCheckoutState> {
  final QuoteAddOnUseCase _quoteAddOnUseCase;
  final SubmitAddOnOrderUseCase _submitAddOnOrderUseCase;

  AddOnCheckoutBloc(
      this._quoteAddOnUseCase,
      this._submitAddOnOrderUseCase,
      ) : super(const AddOnCheckoutInitialState()) {
    on<FetchAddOnQuoteEvent>((event, emit) async {
      emit(const AddOnCheckoutLoadingState());

      final result = await _quoteAddOnUseCase(
        addOnId: event.addOnId,
        paymentMethodId: event.paymentMethodId,
      );

      result.fold(
        onFailure: (failure) => emit(AddOnCheckoutErrorState(failure.message)),
        onSuccess: (data) => emit(AddOnQuoteLoadedState(data)),
      );
    });

    on<SubmitAddOnOrderEvent>((event, emit) async {
      emit(const AddOnCheckoutLoadingState());

      final result = await _submitAddOnOrderUseCase(
        addOnId: event.addOnId,
        paymentMethodId: event.paymentMethodId,
        acceptedFeeInCents: event.acceptedFeeInCents,
        preferredDate: event.preferredDate,
      );

      result.fold(
        onFailure: (failure) {
          if (failure is FeeChangedFailure) {
            emit(AddOnFeeChangedState(
              failure.message,
              newQuote: failure.updatedQuote as AddOnQuoteData?,
            ));
          } else if (failure is RateLimitFailure) {
            emit(AddOnRateLimitedState(
              retryAfterSeconds: failure.retryAfterSeconds,
              message: failure.message,
            ));
          } else {
            emit(AddOnCheckoutErrorState(failure.message));
          }
        },
        onSuccess: (data) => emit(AddOnOrderSuccessState(data)),
      );
    });
  }
}

/*class AddOnCheckoutBloc extends Bloc<AddOnCheckoutEvent, UiState> {
  final Interactor _interactor;

  AddOnCheckoutBloc(this._interactor) : super(const IdleState()) {
    on<FetchAddOnQuoteEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _interactor.quoteAddOn.invoke(
        addOnId: event.addOnId,
        paymentMethodId: event.paymentMethodId,
      );

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<AddOnQuoteResModel>(data)),
      );
    });

    on<SubmitAddOnOrderEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _interactor.createAddOnOrder.invoke(
        addOnId: event.addOnId,
        paymentMethodId: event.paymentMethodId,
        acceptedFeeInCents: event.acceptedFeeInCents,
        preferredDate: event.preferredDate,
      );

      await result.fold(
        onFailure: (failure) async {
          if (failure is FeeChangedFailure) {
            // 409 FEE_CHANGED: fetch updated quote
            final refreshedResult = await _interactor.quoteAddOn.invoke(
              addOnId: event.addOnId,
              paymentMethodId: event.paymentMethodId,
            );
            final refreshedQuote = refreshedResult.dataOrNull?.data;

            emit(AddOnFeeChangedState(
              "The fee has changed. Please review the updated total and confirm.",
              newQuote: refreshedQuote,
            ));
          } else if (failure is RateLimitFailure) {
            emit(AddOnRateLimitedState(
              retryAfterSeconds: failure.retryAfterSeconds,
              message: failure.message,
            ));
          } else {
            emit(ErrorState(failure.message));
          }
        },
        onSuccess: (data) async {
          emit(SuccessState<AddOnOrderResModel>(data));
        },
      );
    });
  }
}*/