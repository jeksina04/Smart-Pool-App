import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer/quotes/approve_quote_use_case.dart';
import '../../../../../domain/use_case/customer/quotes/decline_quote_use_case.dart';
import '../../../../../domain/use_case/customer/quotes/get_quotes_use_case.dart';
import 'quotes_event.dart';
import 'quotes_state.dart';

class QuotesBloc extends Bloc<QuotesEvent, QuotesState> {
  final GetQuotesUseCase _getQuotesUseCase;
  final ApproveQuoteUseCase _approveQuoteUseCase;
  final DeclineQuoteUseCase _declineQuoteUseCase;

  QuotesBloc(
      this._getQuotesUseCase,
      this._approveQuoteUseCase,
      this._declineQuoteUseCase,
      ) : super(const QuotesInitialState()) {
    on<FetchQuotesEvent>((event, emit) async {
      emit(const QuotesLoadingState());
      final result = await _getQuotesUseCase();

      result.fold(
        onFailure: (failure) => emit(QuotesErrorState(failure.message)),
        onSuccess: (data) => emit(QuotesLoadedState(data)),
      );
    });

    on<ApproveQuoteEvent>((event, emit) async {
      emit(const QuotesLoadingState());
      final result = await _approveQuoteUseCase(quoteId: event.quoteId);

      result.fold(
        onFailure: (failure) => emit(QuotesErrorState(failure.message)),
        onSuccess: (data) => emit(QuoteApproveSuccessState(data)),
      );
    });

    on<DeclineQuoteEvent>((event, emit) async {
      emit(const QuotesLoadingState());
      final result = await _declineQuoteUseCase(
        quoteId: event.quoteId,
        reason: event.reason,
      );

      result.fold(
        onFailure: (failure) => emit(QuotesErrorState(failure.message)),
        onSuccess: (data) => emit(QuoteDeclineSuccessState(data)),
      );
    });
  }
}