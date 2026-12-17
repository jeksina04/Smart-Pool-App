abstract class AddOnDetailEvent {
  const AddOnDetailEvent();
}

class FetchAddOnDetailEvent extends AddOnDetailEvent {
  final String id;

  const FetchAddOnDetailEvent(this.id);
}