abstract class CustomerHistoryEvent {
  const CustomerHistoryEvent();
}

class FetchCustomerHistoryEvent extends CustomerHistoryEvent {
  final String kind;
  final int limit;

  const FetchCustomerHistoryEvent({
    this.kind = 'all',
    this.limit = 20,
  });
}