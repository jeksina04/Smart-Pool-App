// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'customer_history_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CustomerHistoryResModel {
  final bool? success;
  final String? message;
  final CustomerHistoryData? data;

  const CustomerHistoryResModel({this.success, this.message, this.data});

  factory CustomerHistoryResModel.fromJson(Map<String, dynamic> json) => _$CustomerHistoryResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerHistoryResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerHistoryData {
  final List<CustomerHistoryItem>? history;

  const CustomerHistoryData({this.history});

  factory CustomerHistoryData.fromJson(Map<String, dynamic> json) => _$CustomerHistoryDataFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerHistoryDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerHistoryItem {
  final String? id;
  final String? visitId;
  final String? kind;
  final String? title;
  final String? workOrderNumber;
  final HistoryCompanyModel? company;
  final String? completedAt;
  final int? durationMinutes;
  final String? technicianName;
  final HistoryVehicleModel? vehicle;
  final String? customerNotes;
  final HistoryTasksModel? tasks;
  final HistoryRatingModel? rating;
  final bool? canRate;
  final int? photoCount;
  final List<HistoryReadingModel>? readings;
  final List<dynamic>? media;
  final List<dynamic>? photos;
  final List<dynamic>? videos;

  const CustomerHistoryItem({
    this.id,
    this.visitId,
    this.kind,
    this.title,
    this.workOrderNumber,
    this.company,
    this.completedAt,
    this.durationMinutes,
    this.technicianName,
    this.vehicle,
    this.customerNotes,
    this.tasks,
    this.rating,
    this.canRate,
    this.photoCount,
    this.readings,
    this.media,
    this.photos,
    this.videos,
  });

  factory CustomerHistoryItem.fromJson(Map<String, dynamic> json) => _$CustomerHistoryItemFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerHistoryItemToJson(this);

  bool get isRepair => kind == 'repair';

  String get formattedDescription {
    if (isRepair) {
      final t = title ?? 'Work order';
      return workOrderNumber != null ? '$t · #$workOrderNumber' : '$t · work order';
    }
    final parts = <String>[];
    if (technicianName != null && technicianName!.isNotEmpty) {
      parts.add(technicianName!);
    }
    if (tasks != null && tasks!.done != null) {
      parts.add('${tasks!.done} tasks');
    }
    if (photoCount != null && photoCount! > 0) {
      parts.add('$photoCount photos');
    }
    return parts.isEmpty ? 'Clean service' : parts.join(' · ');
  }
}

@JsonSerializable(explicitToJson: true)
class HistoryRatingModel {
  final int? rating;
  final String? ratedAt;

  HistoryRatingModel({this.rating, this.ratedAt});

  factory HistoryRatingModel.fromJson(Map<String, dynamic> json) => _$HistoryRatingModelFromJson(json);
  Map<String, dynamic> toJson() => _$HistoryRatingModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class HistoryCompanyModel {
  final String? id;
  final String? name;
  final bool? current;
  final String? until;

  HistoryCompanyModel({this.id, this.name, this.current, this.until});

  factory HistoryCompanyModel.fromJson(Map<String, dynamic> json) => _$HistoryCompanyModelFromJson(json);
  Map<String, dynamic> toJson() => _$HistoryCompanyModelToJson(this);

  String get displayHeader {
    final companyName = name ?? 'Service Company';
    if (current == true) {
      return '$companyName · current';
    } else if (until != null && until!.isNotEmpty) {
      return '$companyName · until $until';
    }
    return companyName;
  }
}

@JsonSerializable(explicitToJson: true)
class HistoryVehicleModel {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  HistoryVehicleModel({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory HistoryVehicleModel.fromJson(Map<String, dynamic> json) => _$HistoryVehicleModelFromJson(json);
  Map<String, dynamic> toJson() => _$HistoryVehicleModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class HistoryTasksModel {
  final int? done;
  final int? total;

  HistoryTasksModel({this.done, this.total});

  factory HistoryTasksModel.fromJson(Map<String, dynamic> json) => _$HistoryTasksModelFromJson(json);
  Map<String, dynamic> toJson() => _$HistoryTasksModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class HistoryReadingModel {
  final String? parameterCode;
  final dynamic value;
  final String? unit;
  final bool? isOutOfRange;
  final dynamic minNormal;
  final dynamic maxNormal;

  HistoryReadingModel({
    this.parameterCode,
    this.value,
    this.unit,
    this.isOutOfRange,
    this.minNormal,
    this.maxNormal,
  });

  factory HistoryReadingModel.fromJson(Map<String, dynamic> json) => _$HistoryReadingModelFromJson(json);
  Map<String, dynamic> toJson() => _$HistoryReadingModelToJson(this);
}

/*class CustomerHistoryResModel {
  final bool? success;
  final String? message;
  final CustomerHistoryData? data;

  CustomerHistoryResModel({this.success, this.message, this.data});

  factory CustomerHistoryResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return CustomerHistoryResModel();
    return CustomerHistoryResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? CustomerHistoryData.fromJson(json['data'])
          : null,
    );
  }
}

class CustomerHistoryData {
  final List<CustomerHistoryItem>? history;

  CustomerHistoryData({this.history});

  factory CustomerHistoryData.fromJson(Map<String, dynamic> json) => CustomerHistoryData(
    history: json['history'] is List
        ? (json['history'] as List)
        .map((i) => CustomerHistoryItem.fromJson(i))
        .toList()
        : [],
  );
}

class CustomerHistoryItem {
  final String? id;
  final String? visitId;
  final String? kind;
  final String? title;
  final String? workOrderNumber;
  final HistoryCompanyModel? company;
  final String? completedAt;
  final int? durationMinutes;
  final String? technicianName;
  final HistoryVehicleModel? vehicle;
  final String? customerNotes;
  final HistoryTasksModel? tasks;
  final HistoryRatingModel? rating;
  final bool? canRate;
  final int? photoCount;
  final List<HistoryReadingModel>? readings;
  final List<dynamic>? media;
  final List<dynamic>? photos;
  final List<dynamic>? videos;

  CustomerHistoryItem({
    this.id,
    this.visitId,
    this.kind,
    this.title,
    this.workOrderNumber,
    this.company,
    this.completedAt,
    this.durationMinutes,
    this.technicianName,
    this.vehicle,
    this.customerNotes,
    this.tasks,
    this.rating,
    this.canRate,
    this.photoCount,
    this.readings,
    this.media,
    this.photos,
    this.videos,
  });

  factory CustomerHistoryItem.fromJson(Map<String, dynamic> json) => CustomerHistoryItem(
    id: json['id']?.toString(),
    visitId: json['visitId']?.toString(),
    kind: json['kind'] as String?,
    title: json['title'] as String?,
    workOrderNumber: json['workOrderNumber']?.toString(),
    company: json['company'] is Map<String, dynamic>
        ? HistoryCompanyModel.fromJson(json['company'])
        : null,
    completedAt: json['completedAt'] as String?,
    durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
    technicianName: json['technicianName'] as String?,
    vehicle: json['vehicle'] is Map<String, dynamic>
        ? HistoryVehicleModel.fromJson(json['vehicle'])
        : null,
    customerNotes: json['customerNotes'] as String?,
    tasks: json['tasks'] is Map<String, dynamic>
        ? HistoryTasksModel.fromJson(json['tasks'])
        : null,
    rating: json['rating'] != null ? HistoryRatingModel.fromJson(json['rating']) : null,
    canRate: json['canRate'] as bool?,
    photoCount: (json['photoCount'] as num?)?.toInt(),
    readings: json['readings'] is List
        ? (json['readings'] as List).map((i) => HistoryReadingModel.fromJson(i)).toList()
        : [],
    media: json['media'] as List<dynamic>?,
    photos: json['photos'] as List<dynamic>?,
    videos: json['videos'] as List<dynamic>?,
  );

  bool get isRepair => kind == 'repair';

  String get formattedDescription {
    if (isRepair) {
      final t = title ?? 'Work order';
      return workOrderNumber != null ? '$t · #$workOrderNumber' : '$t · work order';
    }
    final parts = <String>[];
    if (technicianName != null && technicianName!.isNotEmpty) {
      parts.add(technicianName!);
    }
    if (tasks != null && tasks!.done != null) {
      parts.add('${tasks!.done} tasks');
    }
    if (photoCount != null && photoCount! > 0) {
      parts.add('$photoCount photos');
    }
    return parts.isEmpty ? 'Clean service' : parts.join(' · ');
  }
}

class HistoryRatingModel {
  final int? rating;
  final String? ratedAt;

  HistoryRatingModel({this.rating, this.ratedAt});

  factory HistoryRatingModel.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return HistoryRatingModel(
        rating: (json['rating'] as num?)?.toInt(),
        ratedAt: json['ratedAt'] as String?,
      );
    } else if (json is num) {
      return HistoryRatingModel(rating: json.toInt());
    }
    return HistoryRatingModel();
  }
}

class HistoryCompanyModel {
  final String? id;
  final String? name;
  final bool? current;
  final String? until;

  HistoryCompanyModel({this.id, this.name, this.current, this.until});

  factory HistoryCompanyModel.fromJson(Map<String, dynamic> json) => HistoryCompanyModel(
    id: json['id']?.toString(),
    name: json['name'] as String?,
    current: json['current'] as bool?,
    until: json['until'] as String?,
  );

  String get displayHeader {
    final companyName = name ?? 'Service Company';
    if (current == true) {
      return '$companyName · current';
    } else if (until != null && until!.isNotEmpty) {
      return '$companyName · until $until';
    }
    return companyName;
  }
}

class HistoryVehicleModel {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  HistoryVehicleModel({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory HistoryVehicleModel.fromJson(Map<String, dynamic> json) => HistoryVehicleModel(
    make: json['make'] as String?,
    model: json['model'] as String?,
    color: json['color'] as String?,
    licensePlate: json['licensePlate'] as String?,
    summaryText: json['summaryText'] as String?,
  );
}

class HistoryTasksModel {
  final int? done;
  final int? total;

  HistoryTasksModel({this.done, this.total});

  factory HistoryTasksModel.fromJson(Map<String, dynamic> json) => HistoryTasksModel(
    done: (json['done'] as num?)?.toInt(),
    total: (json['total'] as num?)?.toInt(),
  );
}

class HistoryReadingModel {
  final String? parameterCode;
  final dynamic value;
  final String? unit;
  final bool? isOutOfRange;
  final dynamic minNormal;
  final dynamic maxNormal;

  HistoryReadingModel({
    this.parameterCode,
    this.value,
    this.unit,
    this.isOutOfRange,
    this.minNormal,
    this.maxNormal,
  });

  factory HistoryReadingModel.fromJson(Map<String, dynamic> json) => HistoryReadingModel(
    parameterCode: json['parameterCode'] as String?,
    value: json['value'],
    unit: json['unit'] as String?,
    isOutOfRange: json['isOutOfRange'] as bool?,
    minNormal: json['minNormal'],
    maxNormal: json['maxNormal'],
  );
}*/