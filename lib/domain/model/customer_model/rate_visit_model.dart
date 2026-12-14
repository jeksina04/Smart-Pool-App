// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'rate_visit_model.g.dart';

@JsonSerializable(explicitToJson: true)
class RateVisitResModel {
  final bool? success;
  final String? message;
  final RateVisitData? data;

  RateVisitResModel({this.success, this.message, this.data});

  factory RateVisitResModel.fromJson(Map<String, dynamic> json) => _$RateVisitResModelFromJson(json);
  Map<String, dynamic> toJson() => _$RateVisitResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class RateVisitData {
  final String? visitId;
  final int? rating;
  final String? ratingTechnician;
  final String? googleReviewUrl;
  final bool? isPhase2DualRatingActive;

  RateVisitData({
    this.visitId,
    this.rating,
    this.ratingTechnician,
    this.googleReviewUrl,
    this.isPhase2DualRatingActive,
  });

  factory RateVisitData.fromJson(Map<String, dynamic> json) => _$RateVisitDataFromJson(json);
  Map<String, dynamic> toJson() => _$RateVisitDataToJson(this);
}

/*class RateVisitResModel {
  final bool? success;
  final String? message;
  final RateVisitData? data;

  RateVisitResModel({this.success, this.message, this.data});

  factory RateVisitResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return RateVisitResModel();
    return RateVisitResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? RateVisitData.fromJson(json['data'])
          : null,
    );
  }
}

class RateVisitData {
  final String? visitId;
  final int? rating;
  final String? ratingTechnician;
  final String? googleReviewUrl;
  final bool? isPhase2DualRatingActive;

  RateVisitData({
    this.visitId,
    this.rating,
    this.ratingTechnician,
    this.googleReviewUrl,
    this.isPhase2DualRatingActive,
  });

  factory RateVisitData.fromJson(Map<String, dynamic> json) => RateVisitData(
    visitId: json['visitId']?.toString(),
    rating: (json['rating'] as num?)?.toInt(),
    ratingTechnician: json['ratingTechnician'] as String?,
    googleReviewUrl: json['googleReviewUrl'] as String?,
    isPhase2DualRatingActive: json['isPhase2DualRatingActive'] as bool?,
  );
}*/