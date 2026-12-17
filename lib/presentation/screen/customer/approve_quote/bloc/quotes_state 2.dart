import '../../../../../domain/model/customer_model/quote_model.dart';

sealed class QuotesState {
  const QuotesState();
}

class QuotesInitialState extends QuotesState {
  const QuotesInitialState();
}

class QuotesLoadingState extends QuotesState {
  const QuotesLoadingState();
}

class QuotesLoadedState extends QuotesState {
  final QuotesResModel response;
  const QuotesLoadedState(this.response);
}

class QuoteApproveSuccessState extends QuotesState {
  final ApproveQuoteResModel response;
  const QuoteApproveSuccessState(this.response);
}

class QuoteDeclineSuccessState extends QuotesState {
  final DeclineQuoteResModel response;
  const QuoteDeclineSuccessState(this.response);
}

class QuotesErrorState extends QuotesState {
  final String message;
  const QuotesErrorState(this.message);
}