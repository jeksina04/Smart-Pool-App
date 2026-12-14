// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'visit_detail_model.g.dart';

@JsonSerializable(explicitToJson: true)
class VisitDetailResModel {
  final bool? success;
  final String? message;
  final VisitDetailData? data;

  VisitDetailResModel({this.success, this.message, this.data});

  factory VisitDetailResModel.fromJson(Map<String, dynamic> json) => _$VisitDetailResModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisitDetailResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class VisitDetailData {
  final String? id;
  final String? status;
  final String? scheduledDate;
  final String? arrivedAt;
  final String? completedAt;
  final int? durationMinutes;
  final VisitCompanyModel? company;
  final String? technicianName;
  final VisitVehicleModel? vehicle;
  final List<VisitReadingModel>? readings;
  final VisitTasksData? tasks;
  final List<VisitChemicalItem>? chemicalsAdded;
  final String? customerNotes;
  final List<VisitPhotoModel>? photos;
  final List<dynamic>? videos;
  final VisitRatingModel? rating;
  final bool? canRate;
  final VisitReportModel? report;

  VisitDetailData({
    this.id,
    this.status,
    this.scheduledDate,
    this.arrivedAt,
    this.completedAt,
    this.durationMinutes,
    this.company,
    this.technicianName,
    this.vehicle,
    this.readings,
    this.tasks,
    this.chemicalsAdded,
    this.customerNotes,
    this.photos,
    this.videos,
    this.rating,
    this.canRate,
    this.report,
  });

  factory VisitDetailData.fromJson(Map<String, dynamic> json) => _$VisitDetailDataFromJson(json);
  Map<String, dynamic> toJson() => _$VisitDetailDataToJson(this);

  String get formattedTitle {
    final rawDate = completedAt ?? scheduledDate;
    final formattedDate = _formatShortDate(rawDate);
    final tech = technicianName ?? '';
    if (formattedDate.isNotEmpty && tech.isNotEmpty) {
      return '$formattedDate · $tech';
    } else if (formattedDate.isNotEmpty) {
      return formattedDate;
    }
    return tech.isNotEmpty ? tech : 'Visit Detail';
  }

  String _formatShortDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${dt.day} ${months[dt.month - 1]}';
    } catch (_) {
      return raw;
    }
  }
}

@JsonSerializable(explicitToJson: true)
class VisitCompanyModel {
  final String? name;
  final String? logoUrl;

  VisitCompanyModel({this.name, this.logoUrl});

  factory VisitCompanyModel.fromJson(Map<String, dynamic> json) => _$VisitCompanyModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisitCompanyModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class VisitVehicleModel {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  VisitVehicleModel({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory VisitVehicleModel.fromJson(Map<String, dynamic> json) => _$VisitVehicleModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisitVehicleModelToJson(this);

  String get displayText {
    if (summaryText != null && summaryText!.isNotEmpty) {
      return 'Arrived in $summaryText';
    }
    final parts = [color, make, model].where((e) => e != null && e.isNotEmpty).join(' ');
    if (licensePlate != null && licensePlate!.isNotEmpty) {
      return 'Arrived in $parts · $licensePlate';
    }
    return parts.isNotEmpty ? 'Arrived in $parts' : '';
  }
}

@JsonSerializable(explicitToJson: true)
class VisitReadingModel {
  final String? parameterCode;
  final dynamic value;
  final String? unit;
  final bool? isOutOfRange;
  final dynamic minNormal;
  final dynamic maxNormal;

  VisitReadingModel({
    this.parameterCode,
    this.value,
    this.unit,
    this.isOutOfRange,
    this.minNormal,
    this.maxNormal,
  });

  factory VisitReadingModel.fromJson(Map<String, dynamic> json) => _$VisitReadingModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisitReadingModelToJson(this);

  String get chipLabel {
    final code = _shortCode(parameterCode);
    final valStr = value?.toString() ?? '';
    final u = unit ?? '';
    return '$code $valStr $u'.trim();
  }

  String _shortCode(String? code) {
    switch (code) {
      case 'free_chlorine':
        return 'FC';
      case 'ph':
        return 'pH';
      case 'total_alkalinity':
        return 'TA';
      case 'calcium_hardness':
        return 'CH';
      case 'cya':
        return 'CYA';
      case 'salt':
        return 'Salt';
      case 'temperature':
        return 'Temp';
      case 'filter_pressure':
        return 'Press';
      default:
        return code?.toUpperCase() ?? '';
    }
  }
}

@JsonSerializable(explicitToJson: true)
class VisitTasksData {
  final int? completed;
  final int? total;
  final List<VisitTaskItem>? items;

  VisitTasksData({this.completed, this.total, this.items});

  factory VisitTasksData.fromJson(Map<String, dynamic> json) => _$VisitTasksDataFromJson(json);
  Map<String, dynamic> toJson() => _$VisitTasksDataToJson(this);

  String get countText => '${completed ?? 0} / ${total ?? 0}';

  String get summaryText {
    if (items == null || items!.isEmpty) return '';
    final doneLabels = items!
        .where((i) => i.done == true)
        .map((i) => i.label ?? '')
        .where((l) => l.isNotEmpty)
        .toList();
    return doneLabels.join(' · ');
  }
}

@JsonSerializable(explicitToJson: true)
class VisitTaskItem {
  final String? label;
  final bool? done;
  final bool? skipped;
  final String? skipReason;

  VisitTaskItem({this.label, this.done, this.skipped, this.skipReason});

  factory VisitTaskItem.fromJson(Map<String, dynamic> json) => _$VisitTaskItemFromJson(json);
  Map<String, dynamic> toJson() => _$VisitTaskItemToJson(this);
}

@JsonSerializable(explicitToJson: true)
class VisitChemicalItem {
  final String? name;
  final dynamic quantity;
  final String? unit;

  VisitChemicalItem({this.name, this.quantity, this.unit});

  factory VisitChemicalItem.fromJson(Map<String, dynamic> json) => _$VisitChemicalItemFromJson(json);
  Map<String, dynamic> toJson() => _$VisitChemicalItemToJson(this);

  String get displayText {
    final n = name ?? '';
    final q = quantity?.toString() ?? '';
    final u = unit ?? '';
    if (q.isNotEmpty && u.isNotEmpty) {
      return '$n ×$q $u';
    } else if (q.isNotEmpty) {
      return '$n ×$q';
    }
    return n;
  }
}

@JsonSerializable(explicitToJson: true)
class VisitPhotoModel {
  final String? url;
  final String? playbackUrl;
  final String? subject;

  VisitPhotoModel({this.url, this.playbackUrl, this.subject});

  factory VisitPhotoModel.fromJson(Map<String, dynamic> json) => _$VisitPhotoModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisitPhotoModelToJson(this);

  String get label => subject?.toUpperCase() ?? 'PHOTO';
}

@JsonSerializable(explicitToJson: true)
class VisitRatingModel {
  final int? rating;
  final String? ratedAt;

  VisitRatingModel({this.rating, this.ratedAt});

  factory VisitRatingModel.fromJson(Map<String, dynamic> json) => _$VisitRatingModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisitRatingModelToJson(this);
}

VisitRatingModel? visitRatingFromJson(dynamic json) {
  if (json is Map<String, dynamic>) {
    return VisitRatingModel.fromJson(json);
  }

  if (json is num) {
    return VisitRatingModel(rating: json.toInt());
  }

  return null;
}

dynamic visitRatingToJson(VisitRatingModel? rating) {
  return rating?.toJson();
}

@JsonSerializable(explicitToJson: true)
class VisitReportModel {
  final String? url;
  final String? pdfUrl;

  VisitReportModel({this.url, this.pdfUrl});

  factory VisitReportModel.fromJson(Map<String, dynamic> json) => _$VisitReportModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisitReportModelToJson(this);
}

/*class VisitDetailResModel {
  final bool? success;
  final String? message;
  final VisitDetailData? data;

  VisitDetailResModel({this.success, this.message, this.data});

  factory VisitDetailResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return VisitDetailResModel();
    return VisitDetailResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? VisitDetailData.fromJson(json['data'])
          : null,
    );
  }
}

class VisitDetailData {
  final String? id;
  final String? status;
  final String? scheduledDate;
  final String? arrivedAt;
  final String? completedAt;
  final int? durationMinutes;
  final VisitCompanyModel? company;
  final String? technicianName;
  final VisitVehicleModel? vehicle;
  final List<VisitReadingModel>? readings;
  final VisitTasksData? tasks;
  final List<VisitChemicalItem>? chemicalsAdded;
  final String? customerNotes;
  final List<VisitPhotoModel>? photos;
  final List<dynamic>? videos;
  final VisitRatingModel? rating;
  final bool? canRate;
  final VisitReportModel? report;

  VisitDetailData({
    this.id,
    this.status,
    this.scheduledDate,
    this.arrivedAt,
    this.completedAt,
    this.durationMinutes,
    this.company,
    this.technicianName,
    this.vehicle,
    this.readings,
    this.tasks,
    this.chemicalsAdded,
    this.customerNotes,
    this.photos,
    this.videos,
    this.rating,
    this.canRate,
    this.report,
  });

  factory VisitDetailData.fromJson(Map<String, dynamic> json) {
    return VisitDetailData(
      id: json['id']?.toString(),
      status: json['status'] as String?,
      scheduledDate: json['scheduledDate'] as String?,
      arrivedAt: json['arrivedAt'] as String?,
      completedAt: json['completedAt'] as String?,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      company: json['company'] is Map<String, dynamic>
          ? VisitCompanyModel.fromJson(json['company'])
          : null,
      technicianName: json['technicianName'] as String?,
      vehicle: json['vehicle'] is Map<String, dynamic>
          ? VisitVehicleModel.fromJson(json['vehicle'])
          : null,
      readings: json['readings'] is List
          ? (json['readings'] as List).map((i) => VisitReadingModel.fromJson(i)).toList()
          : [],
      tasks: json['tasks'] is Map<String, dynamic>
          ? VisitTasksData.fromJson(json['tasks'])
          : null,
      chemicalsAdded: json['chemicalsAdded'] is List
          ? (json['chemicalsAdded'] as List)
          .map((i) => VisitChemicalItem.fromJson(i))
          .toList()
          : [],
      customerNotes: json['customerNotes'] as String?,
      photos: json['photos'] is List
          ? (json['photos'] as List).map((i) => VisitPhotoModel.fromJson(i)).toList()
          : [],
      videos: json['videos'] as List<dynamic>?,
      rating: json['rating'] != null ? VisitRatingModel.fromJson(json['rating']) : null,
      canRate: json['canRate'] as bool?,
      report: json['report'] is Map<String, dynamic>
          ? VisitReportModel.fromJson(json['report'])
          : null,
    );
  }

  String get formattedTitle {
    final rawDate = completedAt ?? scheduledDate;
    final formattedDate = _formatShortDate(rawDate);
    final tech = technicianName ?? '';
    if (formattedDate.isNotEmpty && tech.isNotEmpty) {
      return '$formattedDate · $tech';
    } else if (formattedDate.isNotEmpty) {
      return formattedDate;
    }
    return tech.isNotEmpty ? tech : 'Visit Detail';
  }

  String _formatShortDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${dt.day} ${months[dt.month - 1]}';
    } catch (_) {
      return raw;
    }
  }
}

class VisitCompanyModel {
  final String? name;
  final String? logoUrl;

  VisitCompanyModel({this.name, this.logoUrl});

  factory VisitCompanyModel.fromJson(Map<String, dynamic> json) => VisitCompanyModel(
    name: json['name'] as String?,
    logoUrl: json['logoUrl'] as String?,
  );
}

class VisitVehicleModel {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  VisitVehicleModel({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory VisitVehicleModel.fromJson(Map<String, dynamic> json) => VisitVehicleModel(
    make: json['make'] as String?,
    model: json['model'] as String?,
    color: json['color'] as String?,
    licensePlate: json['licensePlate'] as String?,
    summaryText: json['summaryText'] as String?,
  );

  String get displayText {
    if (summaryText != null && summaryText!.isNotEmpty) {
      return 'Arrived in $summaryText';
    }
    final parts = [color, make, model].where((e) => e != null && e.isNotEmpty).join(' ');
    if (licensePlate != null && licensePlate!.isNotEmpty) {
      return 'Arrived in $parts · $licensePlate';
    }
    return parts.isNotEmpty ? 'Arrived in $parts' : '';
  }
}

class VisitReadingModel {
  final String? parameterCode;
  final dynamic value;
  final String? unit;
  final bool? isOutOfRange;
  final dynamic minNormal;
  final dynamic maxNormal;

  VisitReadingModel({
    this.parameterCode,
    this.value,
    this.unit,
    this.isOutOfRange,
    this.minNormal,
    this.maxNormal,
  });

  factory VisitReadingModel.fromJson(Map<String, dynamic> json) => VisitReadingModel(
    parameterCode: json['parameterCode'] as String?,
    value: json['value'],
    unit: json['unit'] as String?,
    isOutOfRange: json['isOutOfRange'] as bool?,
    minNormal: json['minNormal'],
    maxNormal: json['maxNormal'],
  );

  String get chipLabel {
    final code = _shortCode(parameterCode);
    final valStr = value?.toString() ?? '';
    final u = unit ?? '';
    return '$code $valStr $u'.trim();
  }

  String _shortCode(String? code) {
    switch (code) {
      case 'free_chlorine':
        return 'FC';
      case 'ph':
        return 'pH';
      case 'total_alkalinity':
        return 'TA';
      case 'calcium_hardness':
        return 'CH';
      case 'cya':
        return 'CYA';
      case 'salt':
        return 'Salt';
      case 'temperature':
        return 'Temp';
      case 'filter_pressure':
        return 'Press';
      default:
        return code?.toUpperCase() ?? '';
    }
  }
}

class VisitTasksData {
  final int? completed;
  final int? total;
  final List<VisitTaskItem>? items;

  VisitTasksData({this.completed, this.total, this.items});

  factory VisitTasksData.fromJson(Map<String, dynamic> json) => VisitTasksData(
    completed: (json['completed'] as num?)?.toInt(),
    total: (json['total'] as num?)?.toInt(),
    items: json['items'] is List
        ? (json['items'] as List).map((i) => VisitTaskItem.fromJson(i)).toList()
        : [],
  );

  String get countText => '${completed ?? 0} / ${total ?? 0}';

  String get summaryText {
    if (items == null || items!.isEmpty) return '';
    final doneLabels = items!
        .where((i) => i.done == true)
        .map((i) => i.label ?? '')
        .where((l) => l.isNotEmpty)
        .toList();
    return doneLabels.join(' · ');
  }
}

class VisitTaskItem {
  final String? label;
  final bool? done;
  final bool? skipped;
  final String? skipReason;

  VisitTaskItem({this.label, this.done, this.skipped, this.skipReason});

  factory VisitTaskItem.fromJson(Map<String, dynamic> json) => VisitTaskItem(
    label: json['label'] as String?,
    done: json['done'] as bool?,
    skipped: json['skipped'] as bool?,
    skipReason: json['skipReason'] as String?,
  );
}

class VisitChemicalItem {
  final String? name;
  final dynamic quantity;
  final String? unit;

  VisitChemicalItem({this.name, this.quantity, this.unit});

  factory VisitChemicalItem.fromJson(Map<String, dynamic> json) => VisitChemicalItem(
    name: json['name'] as String?,
    quantity: json['quantity'],
    unit: json['unit'] as String?,
  );

  String get displayText {
    final n = name ?? '';
    final q = quantity?.toString() ?? '';
    final u = unit ?? '';
    if (q.isNotEmpty && u.isNotEmpty) {
      return '$n ×$q $u';
    } else if (q.isNotEmpty) {
      return '$n ×$q';
    }
    return n;
  }
}

class VisitPhotoModel {
  final String? url;
  final String? playbackUrl;
  final String? subject;

  VisitPhotoModel({this.url, this.playbackUrl, this.subject});

  factory VisitPhotoModel.fromJson(Map<String, dynamic> json) => VisitPhotoModel(
    url: json['url'] as String?,
    playbackUrl: json['playbackUrl'] as String?,
    subject: json['subject'] as String?,
  );

  String get label => subject?.toUpperCase() ?? 'PHOTO';
}

class VisitRatingModel {
  final int? rating;
  final String? ratedAt;

  VisitRatingModel({this.rating, this.ratedAt});

  factory VisitRatingModel.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return VisitRatingModel(
        rating: (json['rating'] as num?)?.toInt(),
        ratedAt: json['ratedAt'] as String?,
      );
    } else if (json is num) {
      return VisitRatingModel(rating: json.toInt());
    }
    return VisitRatingModel();
  }
}

class VisitReportModel {
  final String? url;
  final String? pdfUrl;

  VisitReportModel({this.url, this.pdfUrl});

  factory VisitReportModel.fromJson(Map<String, dynamic> json) => VisitReportModel(
    url: json['url'] as String?,
    pdfUrl: json['pdfUrl'] as String?,
  );
}*/