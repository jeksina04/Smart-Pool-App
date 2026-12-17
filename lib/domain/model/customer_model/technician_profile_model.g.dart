// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'technician_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TechnicianProfileResModel _$TechnicianProfileResModelFromJson(
        Map<String, dynamic> json) =>
    TechnicianProfileResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : TechnicianProfileData.fromJson(
              json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TechnicianProfileResModelToJson(
        TechnicianProfileResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

TechnicianProfileData _$TechnicianProfileDataFromJson(
        Map<String, dynamic> json) =>
    TechnicianProfileData(
      membershipId: json['membershipId'] as String?,
      name: json['name'] as String?,
      initials: json['initials'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      role: json['role'] as String?,
      companyName: json['companyName'] as String?,
      since: json['since'] as String?,
      backgroundChecked: json['backgroundChecked'] as bool?,
      visitsToYourPool: (json['visitsToYourPool'] as num?)?.toInt(),
      lastVisit: json['lastVisit'] == null
          ? null
          : LastVisitModel.fromJson(json['lastVisit'] as Map<String, dynamic>),
      vehicle: json['vehicle'] == null
          ? null
          : VehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>),
      alsoCovers: (json['alsoCovers'] as List<dynamic>?)
          ?.map((e) => AlsoCoversModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      messageNote: json['messageNote'] as String?,
    );

Map<String, dynamic> _$TechnicianProfileDataToJson(
        TechnicianProfileData instance) =>
    <String, dynamic>{
      'membershipId': instance.membershipId,
      'name': instance.name,
      'initials': instance.initials,
      'avatarUrl': instance.avatarUrl,
      'role': instance.role,
      'companyName': instance.companyName,
      'since': instance.since,
      'backgroundChecked': instance.backgroundChecked,
      'visitsToYourPool': instance.visitsToYourPool,
      'lastVisit': instance.lastVisit?.toJson(),
      'vehicle': instance.vehicle?.toJson(),
      'alsoCovers': instance.alsoCovers?.map((e) => e.toJson()).toList(),
      'messageNote': instance.messageNote,
    };

LastVisitModel _$LastVisitModelFromJson(Map<String, dynamic> json) =>
    LastVisitModel(
      visitId: json['visitId'] as String?,
      completedAt: json['completedAt'] as String?,
    );

Map<String, dynamic> _$LastVisitModelToJson(LastVisitModel instance) =>
    <String, dynamic>{
      'visitId': instance.visitId,
      'completedAt': instance.completedAt,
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

AlsoCoversModel _$AlsoCoversModelFromJson(Map<String, dynamic> json) =>
    AlsoCoversModel(
      membershipId: json['membershipId'] as String?,
      name: json['name'] as String?,
      visits: (json['visits'] as num?)?.toInt(),
      note: json['note'] as String?,
    );

Map<String, dynamic> _$AlsoCoversModelToJson(AlsoCoversModel instance) =>
    <String, dynamic>{
      'membershipId': instance.membershipId,
      'name': instance.name,
      'visits': instance.visits,
      'note': instance.note,
    };
