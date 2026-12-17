// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_documents_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentsResModel _$LegalDocumentsResModelFromJson(
        Map<String, dynamic> json) =>
    LegalDocumentsResModel(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : LegalDocumentsData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LegalDocumentsResModelToJson(
        LegalDocumentsResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data?.toJson(),
    };

LegalDocumentsData _$LegalDocumentsDataFromJson(Map<String, dynamic> json) =>
    LegalDocumentsData(
      documents: (json['documents'] as List<dynamic>?)
              ?.map(
                  (e) => LegalDocumentModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$LegalDocumentsDataToJson(LegalDocumentsData instance) =>
    <String, dynamic>{
      'documents': instance.documents.map((e) => e.toJson()).toList(),
    };

LegalDocumentResModel _$LegalDocumentResModelFromJson(
        Map<String, dynamic> json) =>
    LegalDocumentResModel(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : LegalDocumentModel.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LegalDocumentResModelToJson(
        LegalDocumentResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data?.toJson(),
    };

LegalDocumentModel _$LegalDocumentModelFromJson(Map<String, dynamic> json) =>
    LegalDocumentModel(
      id: json['id'] as String?,
      type: json['type'] as String?,
      scope: json['scope'] as String?,
      title: json['title'] as String?,
      version: json['version'] as String?,
      publishedAt: LegalDocumentModel._dateTimeFromJson(json['publishedAt']),
      updatedAt: LegalDocumentModel._dateTimeFromJson(json['updatedAt']),
      contentMarkdown: json['contentMarkdown'] as String?,
    );

Map<String, dynamic> _$LegalDocumentModelToJson(LegalDocumentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'scope': instance.scope,
      'title': instance.title,
      'version': instance.version,
      'publishedAt': LegalDocumentModel._dateTimeToJson(instance.publishedAt),
      'updatedAt': LegalDocumentModel._dateTimeToJson(instance.updatedAt),
      'contentMarkdown': instance.contentMarkdown,
    };
