// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'upcoming_visit_model.g.dart';

@JsonSerializable(explicitToJson: true)
class UpcomingVisitResModel {
  final bool? success;
  final String? message;
  final UpcomingVisitData? data;

  UpcomingVisitResModel({this.success, this.message, this.data});

  factory UpcomingVisitResModel.fromJson(Map<String, dynamic> json) => _$UpcomingVisitResModelFromJson(json);
  Map<String, dynamic> toJson() => _$UpcomingVisitResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class UpcomingVisitData {
  final String? id;
  final String? scheduledDate;
  final String? status;
  final String? arrivalWindow;
  final String? estimatedArrival;
  final PlannedVisitModel? planned;
  final TechnicianModel? technician;
  final VehicleModelData? vehicle;
  final String? homeownerNote;
  final bool canAddNote;
  final bool canRequestDifferentDay;
  final String? reminderNote;

  UpcomingVisitData({
    this.id,
    this.scheduledDate,
    this.status,
    this.arrivalWindow,
    this.estimatedArrival,
    this.planned,
    this.technician,
    this.vehicle,
    this.homeownerNote,
    this.canAddNote = false,
    this.canRequestDifferentDay = false,
    this.reminderNote,
  });

  factory UpcomingVisitData.fromJson(Map<String, dynamic> json) => _$UpcomingVisitDataFromJson(json);
  Map<String, dynamic> toJson() => _$UpcomingVisitDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PlannedVisitModel {
  final String? title;
  final String? frequency;
  final List<String> tasks;
  final String? workOrderNumber;

  PlannedVisitModel({
    this.title,
    this.frequency,
    this.tasks = const [],
    this.workOrderNumber,
  });

  factory PlannedVisitModel.fromJson(Map<String, dynamic> json) => _$PlannedVisitModelFromJson(json);
  Map<String, dynamic> toJson() => _$PlannedVisitModelToJson(this);

  // Joins all tasks with " · "
  String get formattedTasks => tasks.join(" · ");
}

@JsonSerializable(explicitToJson: true)
class TechnicianModel {
  final String? membershipId;
  final String? name;
  final String? firstName;
  final String? role;
  final String? companyName;

  TechnicianModel({
    this.membershipId,
    this.name,
    this.firstName,
    this.role,
    this.companyName,
  });

  factory TechnicianModel.fromJson(Map<String, dynamic> json) => _$TechnicianModelFromJson(json);
  Map<String, dynamic> toJson() => _$TechnicianModelToJson(this);

  String get displayRoleWithCompany {
    if (role != null && role!.isNotEmpty && companyName != null && companyName!.isNotEmpty) {
      return '$role · $companyName';
    }
    return role ?? companyName ?? '';
  }
}

@JsonSerializable(explicitToJson: true)
class VehicleModelData {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  VehicleModelData({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory VehicleModelData.fromJson(Map<String, dynamic> json) => _$VehicleModelDataFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleModelDataToJson(this);
}

/*class UpcomingVisitResModel {
  final bool? success;
  final String? message;
  final UpcomingVisitData? data;

  UpcomingVisitResModel({this.success, this.message, this.data});

  factory UpcomingVisitResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return UpcomingVisitResModel();
    return UpcomingVisitResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? UpcomingVisitData.fromJson(json['data']) : null,
    );
  }
}

class UpcomingVisitData {
  final String? id;
  final String? scheduledDate;
  final String? status;
  final String? arrivalWindow;
  final String? estimatedArrival;
  final PlannedVisitModel? planned;
  final TechnicianModel? technician;
  final VehicleModelData? vehicle;
  final String? homeownerNote;
  final bool canAddNote;
  final bool canRequestDifferentDay;
  final String? reminderNote;

  UpcomingVisitData({
    this.id,
    this.scheduledDate,
    this.status,
    this.arrivalWindow,
    this.estimatedArrival,
    this.planned,
    this.technician,
    this.vehicle,
    this.homeownerNote,
    this.canAddNote = false,
    this.canRequestDifferentDay = false,
    this.reminderNote,
  });

  factory UpcomingVisitData.fromJson(Map<String, dynamic> json) {
    return UpcomingVisitData(
      id: json['id']?.toString(),
      scheduledDate: json['scheduledDate'] as String?,
      status: json['status'] as String?,
      arrivalWindow: json['arrivalWindow'] as String?,
      estimatedArrival: json['estimatedArrival'] as String?,
      planned: json['planned'] != null
          ? PlannedVisitModel.fromJson(json['planned'])
          : null,
      technician: json['technician'] != null
          ? TechnicianModel.fromJson(json['technician'])
          : null,
      vehicle: json['vehicle'] != null
          ? VehicleModelData.fromJson(json['vehicle'])
          : null,
      homeownerNote: json['homeownerNote'] as String?,
      canAddNote: json['canAddNote'] as bool? ?? false,
      canRequestDifferentDay: json['canRequestDifferentDay'] as bool? ?? false,
      reminderNote: json['reminderNote'] as String?,
    );
  }
}

class PlannedVisitModel {
  final String? title;
  final String? frequency;
  final List<String> tasks;
  final String? workOrderNumber;

  PlannedVisitModel({
    this.title,
    this.frequency,
    this.tasks = const [],
    this.workOrderNumber,
  });

  factory PlannedVisitModel.fromJson(Map<String, dynamic> json) {
    return PlannedVisitModel(
      title: json['title'] as String?,
      frequency: json['frequency'] as String?,
      tasks: json['tasks'] != null
          ? (json['tasks'] as List).map((e) => e.toString()).toList()
          : [],
      workOrderNumber: json['workOrderNumber']?.toString(),
    );
  }

  // Joins all tasks with " · "
  String get formattedTasks => tasks.join(" · ");
}

class TechnicianModel {
  final String? membershipId;
  final String? name;
  final String? firstName;
  final String? role;
  final String? companyName;

  TechnicianModel({
    this.membershipId,
    this.name,
    this.firstName,
    this.role,
    this.companyName,
  });

  factory TechnicianModel.fromJson(Map<String, dynamic> json) {
    return TechnicianModel(
      membershipId: json['membershipId']?.toString(),
      name: json['name'] as String?,
      firstName: json['firstName'] as String?,
      role: json['role'] as String?,
      companyName: json['companyName'] as String?,
    );
  }

  String get displayRoleWithCompany {
    if (role != null && role!.isNotEmpty && companyName != null && companyName!.isNotEmpty) {
      return '$role · $companyName';
    }
    return role ?? companyName ?? '';
  }
}

class VehicleModelData {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  VehicleModelData({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory VehicleModelData.fromJson(Map<String, dynamic> json) {
    return VehicleModelData(
      make: json['make'] as String?,
      model: json['model'] as String?,
      color: json['color'] as String?,
      licensePlate: json['licensePlate'] as String?,
      summaryText: json['summaryText'] as String?,
    );
  }
}*/