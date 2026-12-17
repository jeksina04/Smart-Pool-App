// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs


import 'package:json_annotation/json_annotation.dart';

part 'legal_documents_model.g.dart';

@JsonSerializable(explicitToJson: true)
class LegalDocumentsResModel {
  final bool? success;
  final LegalDocumentsData? data;

  const LegalDocumentsResModel({
    this.success,
    this.data,
  });

  factory LegalDocumentsResModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentsResModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$LegalDocumentsResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class LegalDocumentsData {
  @JsonKey(defaultValue: [])
  final List<LegalDocumentModel> documents;

  const LegalDocumentsData({
    this.documents = const [],
  });

  factory LegalDocumentsData.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentsDataFromJson(json);

  Map<String, dynamic> toJson() =>
      _$LegalDocumentsDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class LegalDocumentResModel {
  final bool? success;
  final LegalDocumentModel? data;

  const LegalDocumentResModel({
    this.success,
    this.data,
  });

  factory LegalDocumentResModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentResModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$LegalDocumentResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class LegalDocumentModel {
  final String? id;
  final String? type;
  final String? scope;
  final String? title;
  final String? version;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? publishedAt;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? updatedAt;

  final String? contentMarkdown;

  const LegalDocumentModel({
    this.id,
    this.type,
    this.scope,
    this.title,
    this.version,
    this.publishedAt,
    this.updatedAt,
    this.contentMarkdown,
  });

  factory LegalDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$LegalDocumentModelToJson(this);

  static DateTime? _dateTimeFromJson(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static String? _dateTimeToJson(DateTime? value) {
    return value?.toIso8601String();
  }
}