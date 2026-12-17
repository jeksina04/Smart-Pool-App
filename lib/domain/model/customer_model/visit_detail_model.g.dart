// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VisitDetailResModel _$VisitDetailResModelFromJson(Map<String, dynamic> json) =>
    VisitDetailResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : VisitDetailData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VisitDetailResModelToJson(
        VisitDetailResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

VisitDetailData _$VisitDetailDataFromJson(Map<String, dynamic> json) =>
    VisitDetailData(
      id: json['id'] as String?,
      status: json['status'] as String?,
      scheduledDate: json['scheduledDate'] as String?,
      arrivedAt: json['arrivedAt'] as String?,
      completedAt: json['completedAt'] as String?,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      company: json['company'] == null
          ? null
          : VisitCompanyModel.fromJson(json['company'] as Map<String, dynamic>),
      technicianName: json['technicianName'] as String?,
      vehicle: json['vehicle'] == null
          ? null
          : VisitVehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>),
      readings: (json['readings'] as List<dynamic>?)
          ?.map((e) => VisitReadingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      tasks: json['tasks'] == null
          ? null
          : VisitTasksData.fromJson(json['tasks'] as Map<String, dynamic>),
      chemicalsAdded: (json['chemicalsAdded'] as List<dynamic>?)
          ?.map((e) => VisitChemicalItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      customerNotes: json['customerNotes'] as String?,
      photos: (json['photos'] as List<dynamic>?)
          ?.map((e) => VisitPhotoModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      videos: json['videos'] as List<dynamic>?,
      rating: json['rating'] == null
          ? null
          : VisitRatingModel.fromJson(json['rating'] as Map<String, dynamic>),
      canRate: json['canRate'] as bool?,
      report: json['report'] == null
          ? null
          : VisitReportModel.fromJson(json['report'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VisitDetailDataToJson(VisitDetailData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'scheduledDate': instance.scheduledDate,
      'arrivedAt': instance.arrivedAt,
      'completedAt': instance.completedAt,
      'durationMinutes': instance.durationMinutes,
      'company': instance.company?.toJson(),
      'technicianName': instance.technicianName,
      'vehicle': instance.vehicle?.toJson(),
      'readings': instance.readings?.map((e) => e.toJson()).toList(),
      'tasks': instance.tasks?.toJson(),
      'chemicalsAdded':
          instance.chemicalsAdded?.map((e) => e.toJson()).toList(),
      'customerNotes': instance.customerNotes,
      'photos': instance.photos?.map((e) => e.toJson()).toList(),
      'videos': instance.videos,
      'rating': instance.rating?.toJson(),
      'canRate': instance.canRate,
      'report': instance.report?.toJson(),
    };

VisitCompanyModel _$VisitCompanyModelFromJson(Map<String, dynamic> json) =>
    VisitCompanyModel(
      name: json['name'] as String?,
      logoUrl: json['logoUrl'] as String?,
    );

Map<String, dynamic> _$VisitCompanyModelToJson(VisitCompanyModel instance) =>
    <String, dynamic>{
      'name': instance.name,
      'logoUrl': instance.logoUrl,
    };

VisitVehicleModel _$VisitVehicleModelFromJson(Map<String, dynamic> json) =>
    VisitVehicleModel(
      make: json['make'] as String?,
      model: json['model'] as String?,
      color: json['color'] as String?,
      licensePlate: json['licensePlate'] as String?,
      summaryText: json['summaryText'] as String?,
    );

Map<String, dynamic> _$VisitVehicleModelToJson(VisitVehicleModel instance) =>
    <String, dynamic>{
      'make': instance.make,
      'model': instance.model,
      'color': instance.color,
      'licensePlate': instance.licensePlate,
      'summaryText': instance.summaryText,
    };

VisitReadingModel _$VisitReadingModelFromJson(Map<String, dynamic> json) =>
    VisitReadingModel(
      parameterCode: json['parameterCode'] as String?,
      value: json['value'],
      unit: json['unit'] as String?,
      isOutOfRange: json['isOutOfRange'] as bool?,
      minNormal: json['minNormal'],
      maxNormal: json['maxNormal'],
    );

Map<String, dynamic> _$VisitReadingModelToJson(VisitReadingModel instance) =>
    <String, dynamic>{
      'parameterCode': instance.parameterCode,
      'value': instance.value,
      'unit': instance.unit,
      'isOutOfRange': instance.isOutOfRange,
      'minNormal': instance.minNormal,
      'maxNormal': instance.maxNormal,
    };

VisitTasksData _$VisitTasksDataFromJson(Map<String, dynamic> json) =>
    VisitTasksData(
      completed: (json['completed'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toInt(),
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => VisitTaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$VisitTasksDataToJson(VisitTasksData instance) =>
    <String, dynamic>{
      'completed': instance.completed,
      'total': instance.total,
      'items': instance.items?.map((e) => e.toJson()).toList(),
    };

VisitTaskItem _$VisitTaskItemFromJson(Map<String, dynamic> json) =>
    VisitTaskItem(
      label: json['label'] as String?,
      done: json['done'] as bool?,
      skipped: json['skipped'] as bool?,
      skipReason: json['skipReason'] as String?,
    );

Map<String, dynamic> _$VisitTaskItemToJson(VisitTaskItem instance) =>
    <String, dynamic>{
      'label': instance.label,
      'done': instance.done,
      'skipped': instance.skipped,
      'skipReason': instance.skipReason,
    };

VisitChemicalItem _$VisitChemicalItemFromJson(Map<String, dynamic> json) =>
    VisitChemicalItem(
      name: json['name'] as String?,
      quantity: json['quantity'],
      unit: json['unit'] as String?,
    );

Map<String, dynamic> _$VisitChemicalItemToJson(VisitChemicalItem instance) =>
    <String, dynamic>{
      'name': instance.name,
      'quantity': instance.quantity,
      'unit': instance.unit,
    };

VisitPhotoModel _$VisitPhotoModelFromJson(Map<String, dynamic> json) =>
    VisitPhotoModel(
      url: json['url'] as String?,
      playbackUrl: json['playbackUrl'] as String?,
      subject: json['subject'] as String?,
    );

Map<String, dynamic> _$VisitPhotoModelToJson(VisitPhotoModel instance) =>
    <String, dynamic>{
      'url': instance.url,
      'playbackUrl': instance.playbackUrl,
      'subject': instance.subject,
    };

VisitRatingModel _$VisitRatingModelFromJson(Map<String, dynamic> json) =>
    VisitRatingModel(
      rating: (json['rating'] as num?)?.toInt(),
      ratedAt: json['ratedAt'] as String?,
    );

Map<String, dynamic> _$VisitRatingModelToJson(VisitRatingModel instance) =>
    <String, dynamic>{
      'rating': instance.rating,
      'ratedAt': instance.ratedAt,
    };

VisitReportModel _$VisitReportModelFromJson(Map<String, dynamic> json) =>
    VisitReportModel(
      url: json['url'] as String?,
      pdfUrl: json['pdfUrl'] as String?,
    );

Map<String, dynamic> _$VisitReportModelToJson(VisitReportModel instance) =>
    <String, dynamic>{
      'url': instance.url,
      'pdfUrl': instance.pdfUrl,
    };
