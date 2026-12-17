// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rate_visit_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RateVisitResModel _$RateVisitResModelFromJson(Map<String, dynamic> json) =>
    RateVisitResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : RateVisitData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RateVisitResModelToJson(RateVisitResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

RateVisitData _$RateVisitDataFromJson(Map<String, dynamic> json) =>
    RateVisitData(
      visitId: json['visitId'] as String?,
      rating: (json['rating'] as num?)?.toInt(),
      ratingTechnician: json['ratingTechnician'] as String?,
      googleReviewUrl: json['googleReviewUrl'] as String?,
      isPhase2DualRatingActive: json['isPhase2DualRatingActive'] as bool?,
    );

Map<String, dynamic> _$RateVisitDataToJson(RateVisitData instance) =>
    <String, dynamic>{
      'visitId': instance.visitId,
      'rating': instance.rating,
      'ratingTechnician': instance.ratingTechnician,
      'googleReviewUrl': instance.googleReviewUrl,
      'isPhase2DualRatingActive': instance.isPhase2DualRatingActive,
    };
