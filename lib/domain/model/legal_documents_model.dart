class LegalDocumentsResModel {
  final bool? success;
  final String? message;
  final LegalDocumentsListData? data;

  LegalDocumentsResModel({
    this.success,
    this.message,
    this.data,
  });

  factory LegalDocumentsResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return LegalDocumentsResModel();
    final errorMap = _asMap(map['error']);
    final msg = (map['message'] ??
            errorMap?['message'] ??
            (map['error'] is String ? map['error'] : null))
        ?.toString();
    return LegalDocumentsResModel(
      success: _parseBool(map['success']),
      message: msg,
      data: map['data'] != null
          ? LegalDocumentsListData.fromJson(map['data'])
          : null,
    );
  }
}

class LegalDocumentsListData {
  final List<LegalDocumentSummary> documents;

  LegalDocumentsListData({this.documents = const []});

  factory LegalDocumentsListData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return LegalDocumentsListData();
    final rawDocs = map['documents'];
    final docs = rawDocs is List
        ? rawDocs.map(LegalDocumentSummary.fromJson).toList()
        : <LegalDocumentSummary>[];
    return LegalDocumentsListData(documents: docs);
  }
}

class LegalDocumentSummary {
  final String? id;
  final String? type;
  final String? scope;
  final String title;
  final String? version;
  final String? publishedAt;

  LegalDocumentSummary({
    this.id,
    this.type,
    this.scope,
    this.title = '',
    this.version,
    this.publishedAt,
  });

  factory LegalDocumentSummary.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return LegalDocumentSummary();
    return LegalDocumentSummary(
      id: _nonEmpty(map['id']),
      type: _nonEmpty(map['type']),
      scope: _nonEmpty(map['scope']),
      title: _nonEmpty(map['title']) ?? '',
      version: _nonEmpty(map['version']),
      publishedAt: _nonEmpty(map['publishedAt'] ?? map['published_at']),
    );
  }
}

class LegalDocumentDetailResModel {
  final bool? success;
  final String? message;
  final LegalDocumentDetailData? data;

  LegalDocumentDetailResModel({
    this.success,
    this.message,
    this.data,
  });

  factory LegalDocumentDetailResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return LegalDocumentDetailResModel();
    final errorMap = _asMap(map['error']);
    final msg = (map['message'] ??
            errorMap?['message'] ??
            (map['error'] is String ? map['error'] : null))
        ?.toString();
    return LegalDocumentDetailResModel(
      success: _parseBool(map['success']),
      message: msg,
      data: map['data'] != null
          ? LegalDocumentDetailData.fromJson(map['data'])
          : null,
    );
  }
}

class LegalDocumentDetailData {
  final String? id;
  final String? type;
  final String? scope;
  final String title;
  final String? version;
  final String? publishedAt;
  final String? updatedAt;
  final String contentMarkdown;

  LegalDocumentDetailData({
    this.id,
    this.type,
    this.scope,
    this.title = '',
    this.version,
    this.publishedAt,
    this.updatedAt,
    this.contentMarkdown = '',
  });

  factory LegalDocumentDetailData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return LegalDocumentDetailData();
    return LegalDocumentDetailData(
      id: _nonEmpty(map['id']),
      type: _nonEmpty(map['type']),
      scope: _nonEmpty(map['scope']),
      title: _nonEmpty(map['title']) ?? '',
      version: _nonEmpty(map['version']),
      publishedAt: _nonEmpty(map['publishedAt'] ?? map['published_at']),
      updatedAt: _nonEmpty(map['updatedAt'] ?? map['updated_at']),
      contentMarkdown:
          (map['contentMarkdown'] ?? map['content_markdown'] ?? '').toString(),
    );
  }
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

String? _nonEmpty(dynamic value) {
  final str = value?.toString().trim() ?? '';
  return str.isEmpty ? null : str;
}

bool? _parseBool(dynamic val) {
  if (val is bool) return val;
  if (val is String) {
    final lower = val.trim().toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  if (val is num) return val != 0;
  return null;
}
