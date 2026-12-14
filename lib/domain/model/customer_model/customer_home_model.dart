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

/*class CustomerHomeResModel {
  final bool? success;
  final String? message;
  final CustomerHomeData? data;

  CustomerHomeResModel({this.success, this.message, this.data});

  factory CustomerHomeResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return CustomerHomeResModel();
    return CustomerHomeResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data:
      json['data'] != null ? CustomerHomeData.fromJson(json['data']) : null,
    );
  }
}

class CustomerHomeData {
  final CustomerInfo? customer;
  final CompanyInfo? company;
  final List<PoolModel>? pools;
  final num? healthScore;
  final String? waterQualityStatus;
  final LatestVisitModel? latestVisit;
  final UpcomingVisitModel? upcomingVisit;
  final BillingModel? billing;
  final Map<String, WaterTrendModel>? waterTrends;

  CustomerHomeData({
    this.customer,
    this.company,
    this.pools,
    this.healthScore,
    this.waterQualityStatus,
    this.latestVisit,
    this.upcomingVisit,
    this.billing,
    this.waterTrends,
  });

  factory CustomerHomeData.fromJson(Map<String, dynamic> json) {
    Map<String, WaterTrendModel>? trendsMap;
    if (json['waterTrends'] != null && json['waterTrends'] is Map) {
      trendsMap = (json['waterTrends'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, WaterTrendModel.fromJson(value)),
      );
    }

    return CustomerHomeData(
      customer: json['customer'] != null
          ? CustomerInfo.fromJson(json['customer'])
          : null,
      company: json['company'] != null
          ? CompanyInfo.fromJson(json['company'])
          : null,
      pools: json['pools'] != null
          ? (json['pools'] as List).map((i) => PoolModel.fromJson(i)).toList()
          : [],
      healthScore: json['healthScore'] as num?,
      waterQualityStatus: json['waterQualityStatus'] as String?,
      latestVisit: json['latestVisit'] != null
          ? LatestVisitModel.fromJson(json['latestVisit'])
          : null,
      upcomingVisit: json['upcomingVisit'] != null
          ? UpcomingVisitModel.fromJson(json['upcomingVisit'])
          : null,
      billing: json['billing'] != null
          ? BillingModel.fromJson(json['billing'])
          : null,
      waterTrends: trendsMap,
    );
  }
}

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

  factory CustomerInfo.fromJson(Map<String, dynamic> json) => CustomerInfo(
        dbId: json['_id']?.toString(),
        id: json['id']?.toString(),
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        firstName: json['firstName'] as String?,
        lastName: json['lastName'] as String?,
        avatarUrl: json['avatarUrl'] as String?,
      );
}

class CompanyInfo {
  final String? id;
  final String? name;
  final String? phone;
  final String? email;
  final String? logoUrl;
  final String? status; // 'active', 'suspended'

  CompanyInfo({this.id, this.name, this.phone, this.email, this.logoUrl, this.status});

  factory CompanyInfo.fromJson(Map<String, dynamic> json) => CompanyInfo(
        id: json['id']?.toString(),
        name: json['name'] as String?,
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        logoUrl: json['logoUrl'] as String?,
        status: json['status'] as String?,
      );

  bool get isSuspended => status?.toLowerCase() == 'suspended';
}

class PoolModel {
  final String? id;
  final String? name;
  final num? volumeGallons;
  final String? sanitizerType;
  final String? surfaceType;

  PoolModel(
      {this.id,
      this.name,
      this.volumeGallons,
      this.sanitizerType,
      this.surfaceType});

  factory PoolModel.fromJson(Map<String, dynamic> json) => PoolModel(
        id: json['id']?.toString(),
        name: json['name'] as String?,
        volumeGallons: json['volumeGallons'] as num?,
        sanitizerType: json['sanitizerType'] as String?,
        surfaceType: json['surfaceType'] as String?,
      );
}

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

  factory LatestVisitModel.fromJson(Map<String, dynamic> json) =>
      LatestVisitModel(
        id: json['id']?.toString(),
        completedAt: json['completedAt'] as String?,
        customerNotes: json['customerNotes'] as String?,
        technicianName: json['technicianName'] as String?,
        readings: json['readings'] != null
            ? (json['readings'] as List)
                .map((i) => ReadingModel.fromJson(i))
                .toList()
            : [],
        media: json['media'] as List?,
        photos: json['photos'] as List?,
        videos: json['videos'] as List?,
      );
}

class ReadingModel {
  final String? parameterCode; // 'free_chlorine', 'ph'
  final num? value;
  final String? unit;
  final bool? isOutOfRange;
  final num? minNormal;
  final num? maxNormal;

  ReadingModel(
      {this.parameterCode,
      this.value,
      this.unit,
      this.isOutOfRange,
      this.minNormal,
      this.maxNormal});

  factory ReadingModel.fromJson(Map<String, dynamic> json) => ReadingModel(
        parameterCode: json['parameterCode'] as String?,
        value: json['value'] as num?,
        unit: json['unit'] as String?,
        isOutOfRange: json['isOutOfRange'] as bool?,
        minNormal: json['minNormal'] as num?,
        maxNormal: json['maxNormal'] as num?,
      );
}

class UpcomingVisitModel {
  final String? id;
  final String? scheduledDate;
  final String? estimatedArrival;
  final String? serviceType;
  final String? kind;
  final String? technicianName;
  final VehicleModel? vehicle;

  UpcomingVisitModel({
    this.id,
    this.scheduledDate,
    this.estimatedArrival,
    this.serviceType,
    this.kind,
    this.technicianName,
    this.vehicle,
  });

  factory UpcomingVisitModel.fromJson(Map<String, dynamic> json) =>
      UpcomingVisitModel(
        id: json['id']?.toString(),
        scheduledDate: json['scheduledDate'] as String?,
        estimatedArrival: json['estimatedArrival'] as String?,
        serviceType: json['serviceType'] as String?,
        kind: json['kind'] as String?,
        technicianName: json['technicianName'] as String?,
        vehicle: json['vehicle'] != null
            ? VehicleModel.fromJson(json['vehicle'])
            : null,
      );
}

class VehicleModel {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  VehicleModel(
      {this.make, this.model, this.color, this.licensePlate, this.summaryText});

  factory VehicleModel.fromJson(Map<String, dynamic> json) => VehicleModel(
        make: json['make'] as String?,
        model: json['model'] as String?,
        color: json['color'] as String?,
        licensePlate: json['licensePlate'] as String?,
        summaryText: json['summaryText'] as String?,
      );
}

class BillingModel {
  final num? totalBalanceDueInCents;
  final int? unpaidInvoicesCount;
  final String? latestPayLink;

  BillingModel(
      {this.totalBalanceDueInCents,
      this.unpaidInvoicesCount,
      this.latestPayLink});

  factory BillingModel.fromJson(Map<String, dynamic> json) => BillingModel(
        totalBalanceDueInCents: json['totalBalanceDueInCents'] as num?,
        unpaidInvoicesCount: json['unpaidInvoicesCount'] as int?,
        latestPayLink: json['latestPayLink'] as String?,
      );
}

class WaterTrendModel {
  final String? parameterCode;
  final String? label;
  final String? unit;
  final num? latest;
  final String? status;
  final String? statusLabel;
  final num? minNormal;
  final num? maxNormal;
  final List<TrendPoint>? points;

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

  factory WaterTrendModel.fromJson(Map<String, dynamic> json) => WaterTrendModel(
    parameterCode: json['parameterCode'] as String?,
    label: json['label'] as String?,
    unit: json['unit'] as String?,
    latest: json['latest'] as num?,
    status: json['status'] as String?,
    statusLabel: json['statusLabel'] as String?,
    minNormal: json['minNormal'] as num?,
    maxNormal: json['maxNormal'] as num?,
    points: json['points'] != null
        ? (json['points'] as List).map((p) => TrendPoint.fromJson(p)).toList()
        : [],
  );
}

class TrendPoint {
  final String? date;
  final num? value;

  TrendPoint({this.date, this.value});

  factory TrendPoint.fromJson(Map<String, dynamic> json) => TrendPoint(
    date: json['date'] as String?,
    value: json['value'] as num?,
  );
}*/