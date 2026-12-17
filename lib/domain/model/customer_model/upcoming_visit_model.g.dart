// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upcoming_visit_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpcomingVisitResModel _$UpcomingVisitResModelFromJson(
        Map<String, dynamic> json) =>
    UpcomingVisitResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : UpcomingVisitData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$UpcomingVisitResModelToJson(
        UpcomingVisitResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

UpcomingVisitData _$UpcomingVisitDataFromJson(Map<String, dynamic> json) =>
    UpcomingVisitData(
      id: json['id'] as String?,
      scheduledDate: json['scheduledDate'] as String?,
      status: json['status'] as String?,
      arrivalWindow: json['arrivalWindow'] as String?,
      estimatedArrival: json['estimatedArrival'] as String?,
      planned: json['planned'] == null
          ? null
          : PlannedVisitModel.fromJson(json['planned'] as Map<String, dynamic>),
      technician: json['technician'] == null
          ? null
          : TechnicianModel.fromJson(
              json['technician'] as Map<String, dynamic>),
      vehicle: json['vehicle'] == null
          ? null
          : VehicleModelData.fromJson(json['vehicle'] as Map<String, dynamic>),
      homeownerNote: json['homeownerNote'] as String?,
      canAddNote: json['canAddNote'] as bool? ?? false,
      canRequestDifferentDay: json['canRequestDifferentDay'] as bool? ?? false,
      reminderNote: json['reminderNote'] as String?,
    );

Map<String, dynamic> _$UpcomingVisitDataToJson(UpcomingVisitData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scheduledDate': instance.scheduledDate,
      'status': instance.status,
      'arrivalWindow': instance.arrivalWindow,
      'estimatedArrival': instance.estimatedArrival,
      'planned': instance.planned?.toJson(),
      'technician': instance.technician?.toJson(),
      'vehicle': instance.vehicle?.toJson(),
      'homeownerNote': instance.homeownerNote,
      'canAddNote': instance.canAddNote,
      'canRequestDifferentDay': instance.canRequestDifferentDay,
      'reminderNote': instance.reminderNote,
    };

PlannedVisitModel _$PlannedVisitModelFromJson(Map<String, dynamic> json) =>
    PlannedVisitModel(
      title: json['title'] as String?,
      frequency: json['frequency'] as String?,
      tasks:
          (json['tasks'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      workOrderNumber: json['workOrderNumber'] as String?,
    );

Map<String, dynamic> _$PlannedVisitModelToJson(PlannedVisitModel instance) =>
    <String, dynamic>{
      'title': instance.title,
      'frequency': instance.frequency,
      'tasks': instance.tasks,
      'workOrderNumber': instance.workOrderNumber,
    };

TechnicianModel _$TechnicianModelFromJson(Map<String, dynamic> json) =>
    TechnicianModel(
      membershipId: json['membershipId'] as String?,
      name: json['name'] as String?,
      firstName: json['firstName'] as String?,
      role: json['role'] as String?,
      companyName: json['companyName'] as String?,
    );

Map<String, dynamic> _$TechnicianModelToJson(TechnicianModel instance) =>
    <String, dynamic>{
      'membershipId': instance.membershipId,
      'name': instance.name,
      'firstName': instance.firstName,
      'role': instance.role,
      'companyName': instance.companyName,
    };

VehicleModelData _$VehicleModelDataFromJson(Map<String, dynamic> json) =>
    VehicleModelData(
      make: json['make'] as String?,
      model: json['model'] as String?,
      color: json['color'] as String?,
      licensePlate: json['licensePlate'] as String?,
      summaryText: json['summaryText'] as String?,
    );

Map<String, dynamic> _$VehicleModelDataToJson(VehicleModelData instance) =>
    <String, dynamic>{
      'make': instance.make,
      'model': instance.model,
      'color': instance.color,
      'licensePlate': instance.licensePlate,
      'summaryText': instance.summaryText,
    };
