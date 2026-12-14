abstract class TechnicianProfileEvent {}

class FetchTechnicianProfileEvent extends TechnicianProfileEvent {
  final String id;
  FetchTechnicianProfileEvent(this.id);
}