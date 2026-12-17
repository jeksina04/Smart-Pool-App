// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_home_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerHomeResModel _$CustomerHomeResModelFromJson(
        Map<String, dynamic> json) =>
    CustomerHomeResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CustomerHomeData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomerHomeResModelToJson(
        CustomerHomeResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

CustomerHomeData _$CustomerHomeDataFromJson(Map<String, dynamic> json) =>
    CustomerHomeData(
      customer: json['customer'] == null
          ? null
          : CustomerInfo.fromJson(json['customer'] as Map<String, dynamic>),
      company: json['company'] == null
          ? null
          : CompanyInfo.fromJson(json['company'] as Map<String, dynamic>),
      servicePaused: json['servicePaused'],
      pools: (json['pools'] as List<dynamic>?)
          ?.map((e) => PoolModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      healthScore: json['healthScore'] as num?,
      waterQualityStatus: json['waterQualityStatus'] as String?,
      latestVisit: json['latestVisit'] == null
          ? null
          : LatestVisitModel.fromJson(
              json['latestVisit'] as Map<String, dynamic>),
      waterTrends: (json['waterTrends'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, WaterTrendModel.fromJson(e as Map<String, dynamic>)),
      ),
      upcomingVisit: json['upcomingVisit'] == null
          ? null
          : UpcomingVisitModel.fromJson(
              json['upcomingVisit'] as Map<String, dynamic>),
      billing: json['billing'] == null
          ? null
          : BillingModel.fromJson(json['billing'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomerHomeDataToJson(CustomerHomeData instance) =>
    <String, dynamic>{
      'customer': instance.customer?.toJson(),
      'company': instance.company?.toJson(),
      'servicePaused': instance.servicePaused,
      'pools': instance.pools?.map((e) => e.toJson()).toList(),
      'healthScore': instance.healthScore,
      'waterQualityStatus': instance.waterQualityStatus,
      'latestVisit': instance.latestVisit?.toJson(),
      'waterTrends':
          instance.waterTrends?.map((k, e) => MapEntry(k, e.toJson())),
      'upcomingVisit': instance.upcomingVisit?.toJson(),
      'billing': instance.billing?.toJson(),
    };

CustomerInfo _$CustomerInfoFromJson(Map<String, dynamic> json) => CustomerInfo(
      dbId: json['dbId'] as String?,
      id: json['id'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
    );

Map<String, dynamic> _$CustomerInfoToJson(CustomerInfo instance) =>
    <String, dynamic>{
      'dbId': instance.dbId,
      'id': instance.id,
      'email': instance.email,
      'phone': instance.phone,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'avatarUrl': instance.avatarUrl,
    };

CompanyInfo _$CompanyInfoFromJson(Map<String, dynamic> json) => CompanyInfo(
      id: json['id'] as String?,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      logoUrl: json['logoUrl'] as String?,
      status: json['status'] as String?,
    );

Map<String, dynamic> _$CompanyInfoToJson(CompanyInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'email': instance.email,
      'logoUrl': instance.logoUrl,
      'status': instance.status,
    };

PoolModel _$PoolModelFromJson(Map<String, dynamic> json) => PoolModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      volumeGallons: json['volumeGallons'] as num?,
      sanitizerType: json['sanitizerType'] as String?,
      surfaceType: json['surfaceType'] as String?,
    );

Map<String, dynamic> _$PoolModelToJson(PoolModel instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'volumeGallons': instance.volumeGallons,
      'sanitizerType': instance.sanitizerType,
      'surfaceType': instance.surfaceType,
    };

LatestVisitModel _$LatestVisitModelFromJson(Map<String, dynamic> json) =>
    LatestVisitModel(
      id: json['id'] as String?,
      completedAt: json['completedAt'] as String?,
      customerNotes: json['customerNotes'] as String?,
      technicianName: json['technicianName'] as String?,
      readings: (json['readings'] as List<dynamic>?)
          ?.map((e) => ReadingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      media: json['media'] as List<dynamic>?,
      photos: json['photos'] as List<dynamic>?,
      videos: json['videos'] as List<dynamic>?,
    );

Map<String, dynamic> _$LatestVisitModelToJson(LatestVisitModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'completedAt': instance.completedAt,
      'customerNotes': instance.customerNotes,
      'technicianName': instance.technicianName,
      'readings': instance.readings?.map((e) => e.toJson()).toList(),
      'media': instance.media,
      'photos': instance.photos,
      'videos': instance.videos,
    };

ReadingModel _$ReadingModelFromJson(Map<String, dynamic> json) => ReadingModel(
      parameterCode: json['parameterCode'] as String?,
      value: json['value'] as num?,
      unit: json['unit'] as String?,
      isOutOfRange: json['isOutOfRange'] as bool?,
      minNormal: json['minNormal'] as num?,
      maxNormal: json['maxNormal'] as num?,
    );

Map<String, dynamic> _$ReadingModelToJson(ReadingModel instance) =>
    <String, dynamic>{
      'parameterCode': instance.parameterCode,
      'value': instance.value,
      'unit': instance.unit,
      'isOutOfRange': instance.isOutOfRange,
      'minNormal': instance.minNormal,
      'maxNormal': instance.maxNormal,
    };

UpcomingVisitModel _$UpcomingVisitModelFromJson(Map<String, dynamic> json) =>
    UpcomingVisitModel(
      id: json['id'] as String?,
      scheduledDate: json['scheduledDate'] as String?,
      estimatedArrival: json['estimatedArrival'] as String?,
      arrivalWindow: json['arrivalWindow'] as String?,
      serviceType: json['serviceType'] as String?,
      kind: json['kind'] as String?,
      technicianName: json['technicianName'] as String?,
      vehicle: json['vehicle'] == null
          ? null
          : VehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$UpcomingVisitModelToJson(UpcomingVisitModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scheduledDate': instance.scheduledDate,
      'estimatedArrival': instance.estimatedArrival,
      'arrivalWindow': instance.arrivalWindow,
      'serviceType': instance.serviceType,
      'kind': instance.kind,
      'technicianName': instance.technicianName,
      'vehicle': instance.vehicle?.toJson(),
    };

VehicleModel _$VehicleModelFromJson(Map<String, dynamic> json) => VehicleModel(
      make: json['make'] as String?,
      model: json['model'] as String?,
      color: json['color'] as String?,
      licensePlate: json['licensePlate'] as String?,
      description: json['description'] as String?,
      summaryText: json['summaryText'] as String?,
    );

Map<String, dynamic> _$VehicleModelToJson(VehicleModel instance) =>
    <String, dynamic>{
      'make': instance.make,
      'model': instance.model,
      'color': instance.color,
      'licensePlate': instance.licensePlate,
      'description': instance.description,
      'summaryText': instance.summaryText,
    };

BillingModel _$BillingModelFromJson(Map<String, dynamic> json) => BillingModel(
      totalBalanceDueInCents: json['totalBalanceDueInCents'] as num?,
      unpaidInvoicesCount: (json['unpaidInvoicesCount'] as num?)?.toInt(),
      latestPayLink: json['latestPayLink'] as String?,
    );

Map<String, dynamic> _$BillingModelToJson(BillingModel instance) =>
    <String, dynamic>{
      'totalBalanceDueInCents': instance.totalBalanceDueInCents,
      'unpaidInvoicesCount': instance.unpaidInvoicesCount,
      'latestPayLink': instance.latestPayLink,
    };

WaterTrendModel _$WaterTrendModelFromJson(Map<String, dynamic> json) =>
    WaterTrendModel(
      parameterCode: json['parameterCode'] as String?,
      label: json['label'] as String?,
      unit: json['unit'] as String?,
      latest: json['latest'] as num?,
      status: json['status'] as String?,
      statusLabel: json['statusLabel'] as String?,
      minNormal: json['minNormal'] as num?,
      maxNormal: json['maxNormal'] as num?,
      points: (json['points'] as List<dynamic>?)
          ?.map((e) => TrendPointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WaterTrendModelToJson(WaterTrendModel instance) =>
    <String, dynamic>{
      'parameterCode': instance.parameterCode,
      'label': instance.label,
      'unit': instance.unit,
      'latest': instance.latest,
      'status': instance.status,
      'statusLabel': instance.statusLabel,
      'minNormal': instance.minNormal,
      'maxNormal': instance.maxNormal,
      'points': instance.points?.map((e) => e.toJson()).toList(),
    };

TrendPointModel _$TrendPointModelFromJson(Map<String, dynamic> json) =>
    TrendPointModel(
      date: json['date'] as String?,
      value: json['value'] as num?,
    );

Map<String, dynamic> _$TrendPointModelToJson(TrendPointModel instance) =>
    <String, dynamic>{
      'date': instance.date,
      'value': instance.value,
    };
