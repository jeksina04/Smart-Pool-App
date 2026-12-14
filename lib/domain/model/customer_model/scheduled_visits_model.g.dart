// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scheduled_visits_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScheduledVisitsResModel _$ScheduledVisitsResModelFromJson(
        Map<String, dynamic> json) =>
    ScheduledVisitsResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : ScheduledVisitsData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ScheduledVisitsResModelToJson(
        ScheduledVisitsResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

ScheduledVisitsData _$ScheduledVisitsDataFromJson(Map<String, dynamic> json) =>
    ScheduledVisitsData(
      nextVisit: json['nextVisit'] == null
          ? null
          : ScheduledVisitModel.fromJson(
              json['nextVisit'] as Map<String, dynamic>),
      comingUp: (json['comingUp'] as List<dynamic>?)
              ?.map((e) =>
                  ScheduledVisitModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      unavailableReasons: (json['unavailableReasons'] as List<dynamic>?)
              ?.map((e) =>
                  UnavailableReasonModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      reminderNote: json['reminderNote'] as String?,
    );

Map<String, dynamic> _$ScheduledVisitsDataToJson(
        ScheduledVisitsData instance) =>
    <String, dynamic>{
      'nextVisit': instance.nextVisit?.toJson(),
      'comingUp': instance.comingUp.map((e) => e.toJson()).toList(),
      'unavailableReasons':
          instance.unavailableReasons.map((e) => e.toJson()).toList(),
      'reminderNote': instance.reminderNote,
    };

ScheduledVisitModel _$ScheduledVisitModelFromJson(Map<String, dynamic> json) =>
    ScheduledVisitModel(
      id: json['id'] as String?,
      scheduledDate: json['scheduledDate'] as String?,
      estimatedArrival: json['estimatedArrival'] as String?,
      serviceType: json['serviceType'] as String?,
      kind: json['kind'] as String?,
      workOrder: json['workOrder'] == null
          ? null
          : WorkOrderModel.fromJson(json['workOrder'] as Map<String, dynamic>),
      technicianName: json['technicianName'] as String?,
      vehicle: json['vehicle'] == null
          ? null
          : VehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>),
      status: json['status'] as String?,
      notAvailable: json['notAvailable'] == null
          ? null
          : NotAvailableModel.fromJson(
              json['notAvailable'] as Map<String, dynamic>),
      canMarkNotAvailable: json['canMarkNotAvailable'] as bool? ?? false,
    );

Map<String, dynamic> _$ScheduledVisitModelToJson(
        ScheduledVisitModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scheduledDate': instance.scheduledDate,
      'estimatedArrival': instance.estimatedArrival,
      'serviceType': instance.serviceType,
      'kind': instance.kind,
      'workOrder': instance.workOrder?.toJson(),
      'technicianName': instance.technicianName,
      'vehicle': instance.vehicle?.toJson(),
      'status': instance.status,
      'notAvailable': instance.notAvailable?.toJson(),
      'canMarkNotAvailable': instance.canMarkNotAvailable,
    };

VehicleModel _$VehicleModelFromJson(Map<String, dynamic> json) => VehicleModel(
      make: json['make'] as String?,
      model: json['model'] as String?,
      color: json['color'] as String?,
      licensePlate: json['licensePlate'] as String?,
      summaryText: json['summaryText'] as String?,
    );

Map<String, dynamic> _$VehicleModelToJson(VehicleModel instance) =>
    <String, dynamic>{
      'make': instance.make,
      'model': instance.model,
      'color': instance.color,
      'licensePlate': instance.licensePlate,
      'summaryText': instance.summaryText,
    };

WorkOrderModel _$WorkOrderModelFromJson(Map<String, dynamic> json) =>
    WorkOrderModel(
      id: json['id'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$WorkOrderModelToJson(WorkOrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
    };

NotAvailableModel _$NotAvailableModelFromJson(Map<String, dynamic> json) =>
    NotAvailableModel(
      reason: json['reason'] as String?,
      label: json['label'] as String?,
      canUndo: json['canUndo'] as bool? ?? false,
    );

Map<String, dynamic> _$NotAvailableModelToJson(NotAvailableModel instance) =>
    <String, dynamic>{
      'reason': instance.reason,
      'label': instance.label,
      'canUndo': instance.canUndo,
    };

UnavailableReasonModel _$UnavailableReasonModelFromJson(
        Map<String, dynamic> json) =>
    UnavailableReasonModel(
      code: json['code'] as String?,
      label: json['label'] as String?,
      needsNote: json['needsNote'] as bool? ?? false,
    );

Map<String, dynamic> _$UnavailableReasonModelToJson(
        UnavailableReasonModel instance) =>
    <String, dynamic>{
      'code': instance.code,
      'label': instance.label,
      'needsNote': instance.needsNote,
    };

VisitUnavailableResModel _$VisitUnavailableResModelFromJson(
        Map<String, dynamic> json) =>
    VisitUnavailableResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : VisitUnavailableData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VisitUnavailableResModelToJson(
        VisitUnavailableResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

VisitAvailableResModel _$VisitAvailableResModelFromJson(
        Map<String, dynamic> json) =>
    VisitAvailableResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : VisitAvailableData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VisitAvailableResModelToJson(
        VisitAvailableResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

VisitAvailableData _$VisitAvailableDataFromJson(Map<String, dynamic> json) =>
    VisitAvailableData(
      visitId: json['visitId'] as String?,
      status: json['status'] as String?,
      message: json['message'] as String?,
    );

Map<String, dynamic> _$VisitAvailableDataToJson(VisitAvailableData instance) =>
    <String, dynamic>{
      'visitId': instance.visitId,
      'status': instance.status,
      'message': instance.message,
    };

VisitUnavailableData _$VisitUnavailableDataFromJson(
        Map<String, dynamic> json) =>
    VisitUnavailableData(
      visitId: json['visitId'] as String?,
      status: json['status'] as String?,
      reason: json['reason'] as String?,
      reasonLabel: json['reasonLabel'] as String?,
      skipReason: json['skipReason'] as String?,
      message: json['message'] as String?,
    );

Map<String, dynamic> _$VisitUnavailableDataToJson(
        VisitUnavailableData instance) =>
    <String, dynamic>{
      'visitId': instance.visitId,
      'status': instance.status,
      'reason': instance.reason,
      'reasonLabel': instance.reasonLabel,
      'skipReason': instance.skipReason,
      'message': instance.message,
    };
