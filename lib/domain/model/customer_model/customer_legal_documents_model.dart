// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs


import 'package:json_annotation/json_annotation.dart';

part 'customer_legal_documents_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CustomerLegalDocumentsResModel {
  final bool? success;
  final CustomerLegalDocumentsData? data;

  const CustomerLegalDocumentsResModel({
    this.success,
    this.data,
  });

  factory CustomerLegalDocumentsResModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerLegalDocumentsResModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CustomerLegalDocumentsResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerLegalDocumentsData {
  @JsonKey(defaultValue: [])
  final List<CustomerLegalDocumentModel> documents;

  const CustomerLegalDocumentsData({
    this.documents = const [],
  });

  factory CustomerLegalDocumentsData.fromJson(Map<String, dynamic> json) =>
      _$CustomerLegalDocumentsDataFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CustomerLegalDocumentsDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerLegalDocumentResModel {
  final bool? success;
  final CustomerLegalDocumentModel? data;

  const CustomerLegalDocumentResModel({
    this.success,
    this.data,
  });

  factory CustomerLegalDocumentResModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerLegalDocumentResModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CustomerLegalDocumentResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerLegalDocumentModel {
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

  const CustomerLegalDocumentModel({
    this.id,
    this.type,
    this.scope,
    this.title,
    this.version,
    this.publishedAt,
    this.updatedAt,
    this.contentMarkdown,
  });

  factory CustomerLegalDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerLegalDocumentModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CustomerLegalDocumentModelToJson(this);

  static DateTime? _dateTimeFromJson(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static String? _dateTimeToJson(DateTime? value) {
    return value?.toIso8601String();
  }
}