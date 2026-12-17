abstract class QuotesEvent {
  const QuotesEvent();
}

class FetchQuotesEvent extends QuotesEvent {
  const FetchQuotesEvent();
}

class ApproveQuoteEvent extends QuotesEvent {
  final String quoteId;
  const ApproveQuoteEvent(this.quoteId);
}

class DeclineQuoteEvent extends QuotesEvent {
  final String quoteId;
  final String? reason;

  const DeclineQuoteEvent(this.quoteId, {this.reason});
}