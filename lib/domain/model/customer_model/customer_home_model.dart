// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'customer_home_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CustomerHomeResModel {
  final bool? success;
  final String? message;
  final CustomerHomeData? data;

  CustomerHomeResModel({this.success, this.message, this.data});

  factory CustomerHomeResModel.fromJson(Map<String, dynamic> json) => _$CustomerHomeResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerHomeResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerHomeData {
  final CustomerInfo? customer;
  final CompanyInfo? company;
  final dynamic servicePaused;
  final List<PoolModel>? pools;
  final num? healthScore;
  final String? waterQualityStatus;
  final LatestVisitModel? latestVisit;
  final Map<String, WaterTrendModel>? waterTrends;
  final UpcomingVisitModel? upcomingVisit;
  final BillingModel? billing;

  CustomerHomeData({
    this.customer,
    this.company,
    this.servicePaused,
    this.pools,
    this.healthScore,
    this.waterQualityStatus,
    this.latestVisit,
    this.waterTrends,
    this.upcomingVisit,
    this.billing,
  });

  factory CustomerHomeData.fromJson(Map<String, dynamic> json) => _$CustomerHomeDataFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerHomeDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerInfo {
  final String? dbId;
  final String? id;
  final String? email;
  final String? phone;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;

  CustomerInfo({
    this.dbId,
    this.id,
    this.email,
    this.phone,
    this.firstName,
    this.lastName,
    this.avatarUrl,
  });

  factory CustomerInfo.fromJson(Map<String, dynamic> json) => _$CustomerInfoFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerInfoToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CompanyInfo {
  final String? id;
  final String? name;
  final String? phone;
  final String? email;
  final String? logoUrl;
  final String? status;

  CompanyInfo({this.id, this.name, this.phone, this.email, this.logoUrl, this.status});

  factory CompanyInfo.fromJson(Map<String, dynamic> json) => _$CompanyInfoFromJson(json);
  Map<String, dynamic> toJson() => _$CompanyInfoToJson(this);

  bool get isSuspended => status?.toLowerCase() == 'suspended';
}

@JsonSerializable(explicitToJson: true)
class PoolModel {
  final String? id;
  final String? name;
  final num? volumeGallons;
  final String? sanitizerType;
  final String? surfaceType;

  PoolModel({this.id, this.name, this.volumeGallons, this.sanitizerType, this.surfaceType});

  factory PoolModel.fromJson(Map<String, dynamic> json) => _$PoolModelFromJson(json);
  Map<String, dynamic> toJson() => _$PoolModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class LatestVisitModel {
  final String? id;
  final String? completedAt;
  final String? customerNotes;
  final String? technicianName;
  final List<ReadingModel>? readings;
  final List<dynamic>? media;
  final List<dynamic>? photos;
  final List<dynamic>? videos;

  LatestVisitModel({
    this.id,
    this.completedAt,
    this.customerNotes,
    this.technicianName,
    this.readings,
    this.media,
    this.photos,
    this.videos,
  });

  factory LatestVisitModel.fromJson(Map<String, dynamic> json) => _$LatestVisitModelFromJson(json);
  Map<String, dynamic> toJson() => _$LatestVisitModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ReadingModel {
  final String? parameterCode;
  final num? value;
  final String? unit;
  final bool? isOutOfRange;
  final num? minNormal;
  final num? maxNormal;

  ReadingModel({
    this.parameterCode,
    this.value,
    this.unit,
    this.isOutOfRange,
    this.minNormal,
    this.maxNormal,
  });

  factory ReadingModel.fromJson(Map<String, dynamic> json) => _$ReadingModelFromJson(json);
  Map<String, dynamic> toJson() => _$ReadingModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class UpcomingVisitModel {
  final String? id;
  final String? scheduledDate;
  final String? estimatedArrival;
  final String? arrivalWindow;
  final String? serviceType;
  final String? kind;
  final String? technicianName;
  final VehicleModel? vehicle;

  UpcomingVisitModel({
    this.id,
    this.scheduledDate,
    this.estimatedArrival,
    this.arrivalWindow,
    this.serviceType,
    this.kind,
    this.technicianName,
    this.vehicle,
  });

  factory UpcomingVisitModel.fromJson(Map<String, dynamic> json) => _$UpcomingVisitModelFromJson(json);
  Map<String, dynamic> toJson() => _$UpcomingVisitModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class VehicleModel {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? description;
  final String? summaryText;

  VehicleModel({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.description,
    this.summaryText,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) => _$VehicleModelFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class BillingModel {
  final num? totalBalanceDueInCents;
  final int? unpaidInvoicesCount;
  final String? latestPayLink;

  BillingModel({
    this.totalBalanceDueInCents,
    this.unpaidInvoicesCount,
    this.latestPayLink,
  });

  factory BillingModel.fromJson(Map<String, dynamic> json) => _$BillingModelFromJson(json);
  Map<String, dynamic> toJson() => _$BillingModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class WaterTrendModel {
  final String? parameterCode;
  final String? label;
  final String? unit;
  final num? latest;
  final String? status;
  final String? statusLabel;
  final num? minNormal;
  final num? maxNormal;
  final List<TrendPointModel>? points;

  WaterTrendModel({
    this.parameterCode,
    this.label,
    this.unit,
    this.latest,
    this.status,
    this.statusLabel,
    this.minNormal,
    this.maxNormal,
    this.points,
  });

  factory WaterTrendModel.fromJson(Map<String, dynamic> json) => _$WaterTrendModelFromJson(json);
  Map<String, dynamic> toJson() => _$WaterTrendModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class TrendPointModel {
  final String? date;
  final num? value;

  TrendPointModel({this.date, this.value});

  factory TrendPointModel.fromJson(Map<String, dynamic> json) => _$TrendPointModelFromJson(json);
  Map<String, dynamic> toJson() => _$TrendPointModelToJson(this);
}