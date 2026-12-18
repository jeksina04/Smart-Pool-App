class TechnicianHelpResModel {
  final bool? success;
  final String? message;
  final TechnicianHelpData? data;

  TechnicianHelpResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianHelpResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianHelpResModel();
    final errorMap = _asMap(map['error']);
    final msg = (map['message'] ??
            errorMap?['message'] ??
            (map['error'] is String ? map['error'] : null))
        ?.toString();
    return TechnicianHelpResModel(
      success: _parseBool(map['success']),
      message: msg,
      data: map['data'] != null ? TechnicianHelpData.fromJson(map['data']) : null,
    );
  }
}

class TechnicianHelpData {
  final TechnicianHelpCompanyContact? companyContact;
  final List<TechnicianHelpFaqItem> faqs;

  TechnicianHelpData({
    this.companyContact,
    this.faqs = const [],
  });

  factory TechnicianHelpData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianHelpData();
    final rawContact = map['companyContact'] ?? map['company_contact'];
    final rawFaqs = map['faqs'];
    final faqs = rawFaqs is List
        ? rawFaqs
            .map(TechnicianHelpFaqItem.fromJson)
            .where((f) => f.question.trim().isNotEmpty)
            .toList()
        : <TechnicianHelpFaqItem>[];
    return TechnicianHelpData(
      companyContact: rawContact != null
          ? TechnicianHelpCompanyContact.fromJson(rawContact)
          : null,
      faqs: faqs,
    );
  }
}

class TechnicianHelpCompanyContact {
  final String? companyName;
  final String? phone;
  final String? email;
  final String? address;
  final String? licenseNumber;

  TechnicianHelpCompanyContact({
    this.companyName,
    this.phone,
    this.email,
    this.address,
    this.licenseNumber,
  });

  factory TechnicianHelpCompanyContact.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianHelpCompanyContact();
    return TechnicianHelpCompanyContact(
      companyName:
          _nonEmptyString(map['companyName'] ?? map['company_name']),
      phone: _nonEmptyString(map['phone']),
      email: _nonEmptyString(map['email']),
      address: _nonEmptyString(map['address']),
      licenseNumber:
          _nonEmptyString(map['licenseNumber'] ?? map['license_number']),
    );
  }
}

class TechnicianHelpFaqItem {
  final String id;
  final String question;
  final String answer;

  const TechnicianHelpFaqItem({
    required this.id,
    required this.question,
    required this.answer,
  });

  factory TechnicianHelpFaqItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) {
      return const TechnicianHelpFaqItem(id: '', question: '', answer: '');
    }
    return TechnicianHelpFaqItem(
      id: map['id']?.toString() ?? '',
      question: map['question']?.toString().trim() ?? '',
      answer: map['answer']?.toString().trim() ?? '',
    );
  }
}

class TechnicianProblemReportResModel {
  final bool? success;
  final String? message;
  final TechnicianProblemReportData? data;

  TechnicianProblemReportResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianProblemReportResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianProblemReportResModel();
    final errorMap = _asMap(map['error']);
    final msg = (map['message'] ??
            errorMap?['message'] ??
            (map['error'] is String ? map['error'] : null))
        ?.toString();
    return TechnicianProblemReportResModel(
      success: _parseBool(map['success']),
      message: msg,
      data: map['data'] != null
          ? TechnicianProblemReportData.fromJson(map['data'])
          : null,
    );
  }
}

class TechnicianProblemReportData {
  final String? id;
  final String? status;
  final bool syncLogAttached;
  final String? message;

  TechnicianProblemReportData({
    this.id,
    this.status,
    this.syncLogAttached = false,
    this.message,
  });

  factory TechnicianProblemReportData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianProblemReportData();
    return TechnicianProblemReportData(
      id: map['id']?.toString(),
      status: map['status']?.toString(),
      syncLogAttached:
          _parseBool(map['syncLogAttached'] ?? map['sync_log_attached']) ??
              false,
      message: _nonEmptyString(map['message']),
    );
  }
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

String? _nonEmptyString(dynamic value) {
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
