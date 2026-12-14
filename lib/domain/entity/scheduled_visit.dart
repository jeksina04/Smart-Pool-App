class ScheduledVisitsEntity {
  final ScheduledVisitItem? nextVisit;
  final List<ScheduledVisitItem> comingUpVisits;
  final String? reminderNote;

  const ScheduledVisitsEntity({
    this.nextVisit,
    required this.comingUpVisits,
    this.reminderNote,
  });
}

class ScheduledVisitItem {
  final String id;
  final String scheduledDate;
  final String estimatedArrival;
  final String serviceType;
  final String technicianName;
  final String status;
  final bool isSkipped;
  final String? skipReason;

  const ScheduledVisitItem({
    required this.id,
    required this.scheduledDate,
    required this.estimatedArrival,
    required this.serviceType,
    required this.technicianName,
    required this.status,
    this.isSkipped = false,
    this.skipReason,
  });
}