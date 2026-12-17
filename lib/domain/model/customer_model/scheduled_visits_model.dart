// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'scheduled_visits_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ScheduledVisitsResModel {
  final bool? success;
  final String? message;
  final ScheduledVisitsData? data;

  const ScheduledVisitsResModel({this.success, this.message, this.data});

  factory ScheduledVisitsResModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduledVisitsResModelFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduledVisitsResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ScheduledVisitsData {
  final ScheduledVisitModel? nextVisit;
  final List<ScheduledVisitModel> comingUp;
  final List<UnavailableReasonModel> unavailableReasons;
  final String? reminderNote;

  const ScheduledVisitsData({
    this.nextVisit,
    this.comingUp = const [],
    this.unavailableReasons = const [],
    this.reminderNote,
  });

  factory ScheduledVisitsData.fromJson(Map<String, dynamic> json) =>
      _$ScheduledVisitsDataFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduledVisitsDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ScheduledVisitModel {
  final String? id;
  final String? scheduledDate;
  final String? estimatedArrival;
  final String? serviceType;
  final String? kind;
  final WorkOrderModel? workOrder;
  final String? technicianName;
  final VehicleModel? vehicle;
  final String? status;
  final NotAvailableModel? notAvailable;
  final bool canMarkNotAvailable;

  const ScheduledVisitModel({
    this.id,
    this.scheduledDate,
    this.estimatedArrival,
    this.serviceType,
    this.kind,
    this.workOrder,
    this.technicianName,
    this.vehicle,
    this.status,
    this.notAvailable,
    this.canMarkNotAvailable = false,
  });

  factory ScheduledVisitModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduledVisitModelFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduledVisitModelToJson(this);

  String get displayTitle => workOrder?.title ?? serviceType ?? "Scheduled Visit";
}

@JsonSerializable(explicitToJson: true)
class VehicleModel {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  const VehicleModel({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) => _$VehicleModelFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class WorkOrderModel {
  final String? id;
  final String? title;

  const WorkOrderModel({this.id, this.title});

  factory WorkOrderModel.fromJson(Map<String, dynamic> json) => _$WorkOrderModelFromJson(json);
  Map<String, dynamic> toJson() => _$WorkOrderModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class NotAvailableModel {
  final String? reason;
  final String? label;
  final bool canUndo;

  NotAvailableModel({
    this.reason,
    this.label,
    this.canUndo = false,
  });

  factory NotAvailableModel.fromJson(Map<String, dynamic> json) => _$NotAvailableModelFromJson(json);
  Map<String, dynamic> toJson() => _$NotAvailableModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class UnavailableReasonModel {
  final String? code;
  final String? label;
  final bool needsNote;

  UnavailableReasonModel({
    this.code,
    this.label,
    this.needsNote = false,
  });

  factory UnavailableReasonModel.fromJson(Map<String, dynamic> json) => _$UnavailableReasonModelFromJson(json);
  Map<String, dynamic> toJson() => _$UnavailableReasonModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class VisitUnavailableResModel {
  final bool? success;
  final String? message;
  final VisitUnavailableData? data;

  VisitUnavailableResModel({this.success, this.message, this.data});

  factory VisitUnavailableResModel.fromJson(Map<String, dynamic> json) => _$VisitUnavailableResModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisitUnavailableResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class VisitAvailableResModel {
  final bool? success;
  final String? message;
  final VisitAvailableData? data;

  VisitAvailableResModel({this.success, this.message, this.data});

  factory VisitAvailableResModel.fromJson(Map<String, dynamic> json) => _$VisitAvailableResModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisitAvailableResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class VisitAvailableData {
  final String? visitId;
  final String? status;
  final String? message;

  VisitAvailableData({
    this.visitId,
    this.status,
    this.message,
  });

  factory VisitAvailableData.fromJson(Map<String, dynamic> json) => _$VisitAvailableDataFromJson(json);
  Map<String, dynamic> toJson() => _$VisitAvailableDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class VisitUnavailableData {
  final String? visitId;
  final String? status;
  final String? reason;
  final String? reasonLabel;
  final String? skipReason;
  final String? message;

  VisitUnavailableData({
    this.visitId,
    this.status,
    this.reason,
    this.reasonLabel,
    this.skipReason,
    this.message,
  });

  factory VisitUnavailableData.fromJson(Map<String, dynamic> json) => _$VisitUnavailableDataFromJson(json);
  Map<String, dynamic> toJson() => _$VisitUnavailableDataToJson(this);
}