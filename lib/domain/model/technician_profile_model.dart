import '../../data/api/api_constants.dart' as api_constants;

class TechnicianProfileResModel {
  final bool? success;
  final String? message;
  final TechnicianProfileData? data;

  TechnicianProfileResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianProfileResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianProfileResModel();
    return TechnicianProfileResModel(
      success: map['success'] as bool?,
      message: map['message']?.toString(),
      data: map['data'] != null
          ? TechnicianProfileData.fromJson(map['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (success != null) map['success'] = success;
    if (message != null) map['message'] = message;
    if (data != null) map['data'] = data!.toJson();
    return map;
  }
}

class TechnicianProfileData {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? name;
  final String? initials;
  final String? avatarUrl;
  final String? badgeId;
  final TechnicianRoleInfo? role;
  final String? companyName;
  final String? memberSince;
  final TechnicianContactInfo? contact;
  final TechnicianRatingInfo? rating;
  final List<TechnicianReviewItem> reviews;
  final TechnicianVehicleInfo? vehicle;
  final TechnicianEmploymentInfo? employment;
  final TechnicianSettingsInfo? settings;
  final List<TechnicianCompanyInfo> companies;

  TechnicianProfileData({
    this.id,
    this.firstName,
    this.lastName,
    this.name,
    this.initials,
    this.avatarUrl,
    this.badgeId,
    this.role,
    this.companyName,
    this.memberSince,
    this.contact,
    this.rating,
    this.reviews = const [],
    this.vehicle,
    this.employment,
    this.settings,
    this.companies = const [],
  });

  TechnicianProfileData copyWith({
    String? avatarUrl,
  }) {
    return TechnicianProfileData(
      id: id,
      firstName: firstName,
      lastName: lastName,
      name: name,
      initials: initials,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      badgeId: badgeId,
      role: role,
      companyName: companyName,
      memberSince: memberSince,
      contact: contact,
      rating: rating,
      reviews: reviews,
      vehicle: vehicle,
      employment: employment,
      settings: settings,
      companies: companies,
    );
  }

  factory TechnicianProfileData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianProfileData();

    final rawReviews = map['reviews'];
    final reviews = rawReviews is List
        ? rawReviews
            .map(TechnicianReviewItem.fromJson)
            .where((r) => r.quote.isNotEmpty)
            .toList()
        : <TechnicianReviewItem>[];

    final rawCompanies = map['companies'];
    final companies = rawCompanies is List
        ? rawCompanies
            .map(TechnicianCompanyInfo.fromJson)
            .where((c) => c.id != null || c.name != null)
            .toList()
        : <TechnicianCompanyInfo>[];

    return TechnicianProfileData(
      id: map['id']?.toString(),
      firstName: map['firstName']?.toString(),
      lastName: map['lastName']?.toString(),
      name: map['name']?.toString(),
      initials: map['initials']?.toString(),
      avatarUrl: map['avatarUrl']?.toString(),
      badgeId: map['badgeId']?.toString(),
      role: map['role'] != null
          ? TechnicianRoleInfo.fromJson(map['role'])
          : null,
      companyName: map['companyName']?.toString(),
      memberSince: map['memberSince']?.toString(),
      contact: map['contact'] != null
          ? TechnicianContactInfo.fromJson(map['contact'])
          : null,
      rating: TechnicianRatingInfo.fromJson(
        map['rating'],
        fallbackCount: _parseInt(
          map['ratingCount'] ?? map['reviewsCount'] ?? map['totalRatings'],
        ),
      ),
      reviews: reviews,
      vehicle: map['vehicle'] != null
          ? TechnicianVehicleInfo.fromJson(map['vehicle'])
          : null,
      employment: map['employment'] != null
          ? TechnicianEmploymentInfo.fromJson(map['employment'])
          : null,
      settings: map['settings'] != null
          ? TechnicianSettingsInfo.fromJson(map['settings'])
          : null,
      companies: companies,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (firstName != null) map['firstName'] = firstName;
    if (lastName != null) map['lastName'] = lastName;
    if (name != null) map['name'] = name;
    if (initials != null) map['initials'] = initials;
    if (avatarUrl != null) map['avatarUrl'] = avatarUrl;
    if (badgeId != null) map['badgeId'] = badgeId;
    if (role != null) map['role'] = role!.toJson();
    if (companyName != null) map['companyName'] = companyName;
    if (memberSince != null) map['memberSince'] = memberSince;
    if (contact != null) map['contact'] = contact!.toJson();
    if (rating != null) map['rating'] = rating!.toJson();
    map['reviews'] = reviews.map((r) => r.toJson()).toList();
    if (vehicle != null) map['vehicle'] = vehicle!.toJson();
    if (employment != null) map['employment'] = employment!.toJson();
    if (settings != null) map['settings'] = settings!.toJson();
    map['companies'] = companies.map((c) => c.toJson()).toList();
    return map;
  }

  String get displayName {
    final explicit = name?.trim() ?? '';
    if (explicit.isNotEmpty) return explicit;
    final combined = [firstName?.trim() ?? '', lastName?.trim() ?? '']
        .where((s) => s.isNotEmpty)
        .join(' ');
    return combined;
  }

  String get resolvedInitials {
    final explicit = initials?.trim() ?? '';
    if (explicit.isNotEmpty) return explicit;
    return initialsFromName(displayName);
  }

  String? get resolvedAvatarUrl => resolveAvatarUrl(avatarUrl);

  static String? resolveAvatarUrl(String? rawUrl) {
    final raw = rawUrl?.trim();
    if (raw == null || raw.isEmpty || raw.toLowerCase() == 'null') {
      return null;
    }
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    if (raw.startsWith('/')) {
      return '${api_constants.baseUrl}$raw';
    }
    return '${api_constants.baseUrl}/$raw';
  }

  bool get canSwitchCompany => companies.length >= 2;

  String? get formattedBadgeId {
    final badge = badgeId?.trim();
    if (badge == null || badge.isEmpty) return null;
    if (badge.toUpperCase().startsWith('ID')) return badge;
    return 'ID $badge';
  }

  String formattedRoleWithBadge({String fallbackRole = 'Technician'}) {
    final roleLabel = role?.label?.trim();
    final badge = formattedBadgeId;
    final parts = <String>[
      if (roleLabel != null && roleLabel.isNotEmpty) roleLabel,
      if (badge != null) badge,
    ];
    if (parts.isEmpty) return fallbackRole;
    return parts.join(' · ');
  }

  static String initialsFromName(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

class TechnicianRoleInfo {
  final String? key;
  final String? label;

  TechnicianRoleInfo({this.key, this.label});

  factory TechnicianRoleInfo.fromJson(dynamic json) {
    if (json is String) {
      return TechnicianRoleInfo(key: json, label: json);
    }
    final map = _asMap(json);
    if (map == null) return TechnicianRoleInfo();
    return TechnicianRoleInfo(
      key: map['key']?.toString(),
      label: map['label']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (key != null) map['key'] = key;
    if (label != null) map['label'] = label;
    return map;
  }
}

class TechnicianContactInfo {
  final String? phone;
  final String? email;

  TechnicianContactInfo({this.phone, this.email});

  factory TechnicianContactInfo.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianContactInfo();
    return TechnicianContactInfo(
      phone: map['phone']?.toString(),
      email: map['email']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (phone != null) map['phone'] = phone;
    if (email != null) map['email'] = email;
    return map;
  }
}

class TechnicianRatingInfo {
  final double? average;
  final int? count;

  TechnicianRatingInfo({this.average, this.count});

  static TechnicianRatingInfo? fromJson(dynamic json, {int? fallbackCount}) {
    if (json == null && fallbackCount == null) return null;
    if (json is num) {
      return TechnicianRatingInfo(
        average: json.toDouble(),
        count: fallbackCount,
      );
    }
    if (json is String) {
      final parsed = double.tryParse(json);
      if (parsed == null && fallbackCount == null) return null;
      return TechnicianRatingInfo(average: parsed, count: fallbackCount);
    }
    final map = _asMap(json);
    if (map == null) {
      return fallbackCount != null
          ? TechnicianRatingInfo(count: fallbackCount)
          : null;
    }
    final avg = _parseDouble(
      map['average'] ?? map['score'] ?? map['rating'] ?? map['value'],
    );
    final cnt = _parseInt(
          map['count'] ??
              map['total'] ??
              map['totalRatings'] ??
              map['reviewsCount'],
        ) ??
        fallbackCount;
    if (avg == null && cnt == null) return null;
    return TechnicianRatingInfo(average: avg, count: cnt);
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (average != null) map['average'] = average;
    if (count != null) map['count'] = count;
    return map;
  }
}

class TechnicianReviewItem {
  final String quote;
  final String? author;
  final String? date;
  final double? rating;

  TechnicianReviewItem({
    required this.quote,
    this.author,
    this.date,
    this.rating,
  });

  factory TechnicianReviewItem.fromJson(dynamic json) {
    if (json is String) {
      return TechnicianReviewItem(quote: json.trim());
    }
    final map = _asMap(json);
    if (map == null) return TechnicianReviewItem(quote: '');
    final text = (map['quote'] ??
            map['comment'] ??
            map['text'] ??
            map['review'] ??
            map['body'] ??
            '')
        .toString()
        .trim();
    return TechnicianReviewItem(
      quote: text,
      author: (map['author'] ??
              map['customerName'] ??
              map['reviewerName'] ??
              map['name'])
          ?.toString(),
      date: (map['date'] ?? map['dateLabel'] ?? map['createdAt'])?.toString(),
      rating: _parseDouble(map['rating'] ?? map['score']),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'quote': quote};
    if (author != null) map['author'] = author;
    if (date != null) map['date'] = date;
    if (rating != null) map['rating'] = rating;
    return map;
  }
}

class TechnicianVehicleInfo {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  TechnicianVehicleInfo({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory TechnicianVehicleInfo.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianVehicleInfo();
    return TechnicianVehicleInfo(
      make: map['make']?.toString(),
      model: map['model']?.toString(),
      color: map['color']?.toString(),
      licensePlate: map['licensePlate']?.toString(),
      summaryText: map['summaryText']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (make != null) map['make'] = make;
    if (model != null) map['model'] = model;
    if (color != null) map['color'] = color;
    if (licensePlate != null) map['licensePlate'] = licensePlate;
    if (summaryText != null) map['summaryText'] = summaryText;
    return map;
  }

  String get displayTitle {
    final titleParts = [
      color?.trim() ?? '',
      make?.trim() ?? '',
      model?.trim() ?? '',
    ].where((s) => s.isNotEmpty).join(' ');
    if (titleParts.isNotEmpty) return titleParts;
    return summaryText?.trim() ?? '';
  }

  String get displaySubtitle {
    final plate = licensePlate?.trim() ?? '';
    if (plate.isNotEmpty) {
      return 'Plate $plate · assigned by the office';
    }
    final summary = summaryText?.trim() ?? '';
    if (summary.isNotEmpty && summary != displayTitle) {
      return summary;
    }
    return 'Assigned by the office';
  }
}

class TechnicianEmploymentInfo {
  final String? payType;
  final List<String> skills;
  final String? workersCompClass;
  final String? note;

  TechnicianEmploymentInfo({
    this.payType,
    this.skills = const [],
    this.workersCompClass,
    this.note,
  });

  factory TechnicianEmploymentInfo.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianEmploymentInfo();
    final rawSkills = map['skills'];
    final skills = rawSkills is List
        ? rawSkills
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];
    return TechnicianEmploymentInfo(
      payType: map['payType']?.toString(),
      skills: skills,
      workersCompClass: map['workersCompClass']?.toString(),
      note: map['note']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (payType != null) map['payType'] = payType;
    map['skills'] = skills;
    if (workersCompClass != null) map['workersCompClass'] = workersCompClass;
    if (note != null) map['note'] = note;
    return map;
  }
}

class TechnicianSettingsInfo {
  final bool? pushNotifications;
  final bool? dataSaverWifiOnly;
  final String? units;
  final String? photoQuality;
  final bool? shareLocationDuringJob;

  TechnicianSettingsInfo({
    this.pushNotifications,
    this.dataSaverWifiOnly,
    this.units,
    this.photoQuality,
    this.shareLocationDuringJob,
  });

  factory TechnicianSettingsInfo.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianSettingsInfo();
    return TechnicianSettingsInfo(
      pushNotifications: _parseBool(
          map['pushNotifications'] ?? map['push_notifications']),
      dataSaverWifiOnly: _parseBool(
          map['dataSaverWifiOnly'] ?? map['data_saver_wifi_only']),
      units: map['units']?.toString(),
      photoQuality: (map['photoQuality'] ?? map['photo_quality'])?.toString(),
      shareLocationDuringJob: _parseBool(map['shareLocationDuringJob'] ??
          map['share_location_during_job']),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (pushNotifications != null) map['pushNotifications'] = pushNotifications;
    if (dataSaverWifiOnly != null) map['dataSaverWifiOnly'] = dataSaverWifiOnly;
    if (units != null) map['units'] = units;
    if (photoQuality != null) map['photoQuality'] = photoQuality;
    if (shareLocationDuringJob != null) {
      map['shareLocationDuringJob'] = shareLocationDuringJob;
    }
    return map;
  }
}

class TechnicianCompanyInfo {
  final String? id;
  final String? name;
  final bool isCurrent;
  final String? roleLabel;
  final String? initials;
  final String? status;

  TechnicianCompanyInfo({
    this.id,
    this.name,
    this.isCurrent = false,
    this.roleLabel,
    this.initials,
    this.status,
  });

  factory TechnicianCompanyInfo.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianCompanyInfo();
    final companyName = (map['name'] ?? map['companyName'])?.toString();
    final roleField = map['role'];
    String? parsedRoleLabel = map['roleLabel']?.toString();
    if (parsedRoleLabel == null && roleField is Map) {
      parsedRoleLabel = roleField['label']?.toString();
    } else if (parsedRoleLabel == null && roleField is String) {
      parsedRoleLabel = roleField;
    }
    return TechnicianCompanyInfo(
      id: map['id']?.toString(),
      name: companyName,
      isCurrent: _parseBool(map['isCurrent'] ?? map['current']) ?? false,
      roleLabel: parsedRoleLabel,
      initials: map['initials']?.toString(),
      status: map['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'isCurrent': isCurrent,
    };
    if (id != null) map['id'] = id;
    if (name != null) map['name'] = name;
    if (roleLabel != null) map['roleLabel'] = roleLabel;
    if (initials != null) map['initials'] = initials;
    if (status != null) map['status'] = status;
    return map;
  }
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

int? _parseInt(dynamic val) {
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val.trim());
  return null;
}

double? _parseDouble(dynamic val) {
  if (val is double) return val;
  if (val is num) return val.toDouble();
  if (val is String) return double.tryParse(val.trim());
  return null;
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

class TechnicianProfilePhotoResModel {
  final bool? success;
  final String? message;
  final String? avatarUrl;

  TechnicianProfilePhotoResModel({
    this.success,
    this.message,
    this.avatarUrl,
  });

  factory TechnicianProfilePhotoResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianProfilePhotoResModel();
    final dataMap = _asMap(map['data']);
    final errorMap = _asMap(map['error']);
    final msg = (map['message'] ??
            errorMap?['message'] ??
            (map['error'] is String ? map['error'] : null))
        ?.toString();
    final rawAvatar = (dataMap?['avatarUrl'] ??
            dataMap?['avatar_url'] ??
            map['avatarUrl'] ??
            map['avatar_url'])
        ?.toString()
        .trim();
    return TechnicianProfilePhotoResModel(
      success: _parseBool(map['success']),
      message: msg,
      avatarUrl: (rawAvatar != null && rawAvatar.isNotEmpty) ? rawAvatar : null,
    );
  }
}
