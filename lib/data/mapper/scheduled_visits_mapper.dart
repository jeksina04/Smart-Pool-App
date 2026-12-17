import '../../domain/entity/scheduled_visit.dart';
import '../../domain/model/customer_model/scheduled_visits_model.dart';

extension ScheduledVisitsDataMapper on ScheduledVisitsData {
  ScheduledVisitsEntity toDomain() {
    return ScheduledVisitsEntity(
      nextVisit: nextVisit != null ? _mapItem(nextVisit!) : null,
      comingUpVisits: comingUp.map((i) => _mapItem(i)).toList(),
      reminderNote: reminderNote,
    );
  }

  ScheduledVisitItem _mapItem(ScheduledVisitModel model) {
    return ScheduledVisitItem(
      id: model.id ?? '',
      scheduledDate: model.scheduledDate ?? '',
      estimatedArrival: model.estimatedArrival ?? '',
      serviceType: model.serviceType ?? '',
      technicianName: model.technicianName ?? '',
      status: model.status ?? 'scheduled',
      isSkipped: model.status == 'skipped',
      skipReason: model.notAvailable?.label ?? model.notAvailable?.reason,
    );
  }
}