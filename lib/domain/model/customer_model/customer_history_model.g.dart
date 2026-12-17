// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerHistoryResModel _$CustomerHistoryResModelFromJson(
        Map<String, dynamic> json) =>
    CustomerHistoryResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CustomerHistoryData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomerHistoryResModelToJson(
        CustomerHistoryResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

CustomerHistoryData _$CustomerHistoryDataFromJson(Map<String, dynamic> json) =>
    CustomerHistoryData(
      history: (json['history'] as List<dynamic>?)
          ?.map((e) => CustomerHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CustomerHistoryDataToJson(
        CustomerHistoryData instance) =>
    <String, dynamic>{
      'history': instance.history?.map((e) => e.toJson()).toList(),
    };

CustomerHistoryItem _$CustomerHistoryItemFromJson(Map<String, dynamic> json) =>
    CustomerHistoryItem(
      id: json['id'] as String?,
      visitId: json['visitId'] as String?,
      kind: json['kind'] as String?,
      title: json['title'] as String?,
      workOrderNumber: json['workOrderNumber'] as String?,
      company: json['company'] == null
          ? null
          : HistoryCompanyModel.fromJson(
              json['company'] as Map<String, dynamic>),
      completedAt: json['completedAt'] as String?,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      technicianName: json['technicianName'] as String?,
      vehicle: json['vehicle'] == null
          ? null
          : HistoryVehicleModel.fromJson(
              json['vehicle'] as Map<String, dynamic>),
      customerNotes: json['customerNotes'] as String?,
      tasks: json['tasks'] == null
          ? null
          : HistoryTasksModel.fromJson(json['tasks'] as Map<String, dynamic>),
      rating: json['rating'] == null
          ? null
          : HistoryRatingModel.fromJson(json['rating'] as Map<String, dynamic>),
      canRate: json['canRate'] as bool?,
      photoCount: (json['photoCount'] as num?)?.toInt(),
      readings: (json['readings'] as List<dynamic>?)
          ?.map((e) => HistoryReadingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      media: json['media'] as List<dynamic>?,
      photos: json['photos'] as List<dynamic>?,
      videos: json['videos'] as List<dynamic>?,
    );

Map<String, dynamic> _$CustomerHistoryItemToJson(
        CustomerHistoryItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'visitId': instance.visitId,
      'kind': instance.kind,
      'title': instance.title,
      'workOrderNumber': instance.workOrderNumber,
      'company': instance.company?.toJson(),
      'completedAt': instance.completedAt,
      'durationMinutes': instance.durationMinutes,
      'technicianName': instance.technicianName,
      'vehicle': instance.vehicle?.toJson(),
      'customerNotes': instance.customerNotes,
      'tasks': instance.tasks?.toJson(),
      'rating': instance.rating?.toJson(),
      'canRate': instance.canRate,
      'photoCount': instance.photoCount,
      'readings': instance.readings?.map((e) => e.toJson()).toList(),
      'media': instance.media,
      'photos': instance.photos,
      'videos': instance.videos,
    };

HistoryRatingModel _$HistoryRatingModelFromJson(Map<String, dynamic> json) =>
    HistoryRatingModel(
      rating: (json['rating'] as num?)?.toInt(),
      ratedAt: json['ratedAt'] as String?,
    );

Map<String, dynamic> _$HistoryRatingModelToJson(HistoryRatingModel instance) =>
    <String, dynamic>{
      'rating': instance.rating,
      'ratedAt': instance.ratedAt,
    };

HistoryCompanyModel _$HistoryCompanyModelFromJson(Map<String, dynamic> json) =>
    HistoryCompanyModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      current: json['current'] as bool?,
      until: json['until'] as String?,
    );

Map<String, dynamic> _$HistoryCompanyModelToJson(
        HistoryCompanyModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'current': instance.current,
      'until': instance.until,
    };

HistoryVehicleModel _$HistoryVehicleModelFromJson(Map<String, dynamic> json) =>
    HistoryVehicleModel(
      make: json['make'] as String?,
      model: json['model'] as String?,
      color: json['color'] as String?,
      licensePlate: json['licensePlate'] as String?,
      summaryText: json['summaryText'] as String?,
    );

Map<String, dynamic> _$HistoryVehicleModelToJson(
        HistoryVehicleModel instance) =>
    <String, dynamic>{
      'make': instance.make,
      'model': instance.model,
      'color': instance.color,
      'licensePlate': instance.licensePlate,
      'summaryText': instance.summaryText,
    };

HistoryTasksModel _$HistoryTasksModelFromJson(Map<String, dynamic> json) =>
    HistoryTasksModel(
      done: (json['done'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toInt(),
    );

Map<String, dynamic> _$HistoryTasksModelToJson(HistoryTasksModel instance) =>
    <String, dynamic>{
      'done': instance.done,
      'total': instance.total,
    };

HistoryReadingModel _$HistoryReadingModelFromJson(Map<String, dynamic> json) =>
    HistoryReadingModel(
      parameterCode: json['parameterCode'] as String?,
      value: json['value'],
      unit: json['unit'] as String?,
      isOutOfRange: json['isOutOfRange'] as bool?,
      minNormal: json['minNormal'],
      maxNormal: json['maxNormal'],
    );

Map<String, dynamic> _$HistoryReadingModelToJson(
        HistoryReadingModel instance) =>
    <String, dynamic>{
      'parameterCode': instance.parameterCode,
      'value': instance.value,
      'unit': instance.unit,
      'isOutOfRange': instance.isOutOfRange,
      'minNormal': instance.minNormal,
      'maxNormal': instance.maxNormal,
    };
