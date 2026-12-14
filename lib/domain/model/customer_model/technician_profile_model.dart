// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'technician_profile_model.g.dart';

@JsonSerializable(explicitToJson: true)
class TechnicianProfileResModel {
  final bool? success;
  final String? message;
  final TechnicianProfileData? data;

  TechnicianProfileResModel({this.success, this.message, this.data});

  factory TechnicianProfileResModel.fromJson(Map<String, dynamic> json) => _$TechnicianProfileResModelFromJson(json);
  Map<String, dynamic> toJson() => _$TechnicianProfileResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class TechnicianProfileData {
  final String? membershipId;
  final String? name;
  final String? initials;
  final String? avatarUrl;
  final String? role;
  final String? companyName;
  final String? since;
  final bool? backgroundChecked;
  final int? visitsToYourPool;
  final LastVisitModel? lastVisit;
  final VehicleModel? vehicle;
  final List<AlsoCoversModel>? alsoCovers;
  final String? messageNote;

  TechnicianProfileData({
    this.membershipId,
    this.name,
    this.initials,
    this.avatarUrl,
    this.role,
    this.companyName,
    this.since,
    this.backgroundChecked,
    this.visitsToYourPool,
    this.lastVisit,
    this.vehicle,
    this.alsoCovers,
    this.messageNote,
  });

  factory TechnicianProfileData.fromJson(Map<String, dynamic> json) => _$TechnicianProfileDataFromJson(json);
  Map<String, dynamic> toJson() => _$TechnicianProfileDataToJson(this);

  String get formattedSince {
    if (since == null || since!.isEmpty) return '';
    try {
      final dt = DateTime.parse(since!).toLocal();
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return since!;
    }
  }

  String get roleSubtitle {
    final parts = <String>[];
    if (role != null && role!.isNotEmpty) parts.add(role!);
    if (companyName != null && companyName!.isNotEmpty) parts.add(companyName!);
    return parts.join(' · ');
  }

  String get experienceText {
    final comp = companyName ?? '';
    final formattedDate = formattedSince;
    final bgCheck = backgroundChecked == true ? ' · background checked' : '';

    if (comp.isNotEmpty && formattedDate.isNotEmpty) {
      return 'With $comp since $formattedDate$bgCheck';
    } else if (formattedDate.isNotEmpty) {
      return 'Since $formattedDate$bgCheck';
    }
    return bgCheck.startsWith(' · ') ? bgCheck.substring(3) : bgCheck;
  }
}

@JsonSerializable(explicitToJson: true)
class LastVisitModel {
  final String? visitId;
  final String? completedAt;

  LastVisitModel({this.visitId, this.completedAt});

  factory LastVisitModel.fromJson(Map<String, dynamic> json) => _$LastVisitModelFromJson(json);
  Map<String, dynamic> toJson() => _$LastVisitModelToJson(this);

  String get formattedDate {
    if (completedAt == null || completedAt!.isEmpty) return '';
    try {
      final dt = DateTime.parse(completedAt!).toLocal();
      final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${days[dt.weekday - 1]} ${dt.day} ${months[dt.month - 1]}';
    } catch (_) {
      return completedAt!;
    }
  }
}

@JsonSerializable(explicitToJson: true)
class VehicleModel {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  VehicleModel({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) => _$VehicleModelFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleModelToJson(this);

  String get displayVehicleInfo {
    if (summaryText != null && summaryText!.isNotEmpty) return summaryText!;
    final parts = <String>[];
    final carDesc = [color, make, model].where((e) => e != null && e.isNotEmpty).join(' ');
    if (carDesc.isNotEmpty) parts.add(carDesc);
    if (licensePlate != null && licensePlate!.isNotEmpty) parts.add(licensePlate!);
    return parts.join(' · ');
  }
}

@JsonSerializable(explicitToJson: true)
class AlsoCoversModel {
  final String? membershipId;
  final String? name;
  final int? visits;
  final String? note;

  AlsoCoversModel({this.membershipId, this.name, this.visits, this.note});

  factory AlsoCoversModel.fromJson(Map<String, dynamic> json) => _$AlsoCoversModelFromJson(json);
  Map<String, dynamic> toJson() => _$AlsoCoversModelToJson(this);

  String get subtitleText {
    final parts = <String>[];
    if (note != null && note!.isNotEmpty) parts.add(note!);
    if (visits != null && visits! > 0) {
      parts.add('$visits visit${visits == 1 ? '' : 's'}');
    }
    return parts.join(' · ');
  }
}

/*class TechnicianProfileResModel {
  final bool? success;
  final String? message;
  final TechnicianProfileData? data;

  TechnicianProfileResModel({this.success, this.message, this.data});

  factory TechnicianProfileResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return TechnicianProfileResModel();
    return TechnicianProfileResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? TechnicianProfileData.fromJson(json['data'])
          : null,
    );
  }
}

class TechnicianProfileData {
  final String? membershipId;
  final String? name;
  final String? initials;
  final String? avatarUrl;
  final String? role;
  final String? companyName;
  final String? since;
  final bool? backgroundChecked;
  final int? visitsToYourPool;
  final LastVisitModel? lastVisit;
  final VehicleModel? vehicle;
  final List<AlsoCoversModel>? alsoCovers;
  final String? messageNote;

  TechnicianProfileData({
    this.membershipId,
    this.name,
    this.initials,
    this.avatarUrl,
    this.role,
    this.companyName,
    this.since,
    this.backgroundChecked,
    this.visitsToYourPool,
    this.lastVisit,
    this.vehicle,
    this.alsoCovers,
    this.messageNote,
  });

  factory TechnicianProfileData.fromJson(Map<String, dynamic> json) =>
      TechnicianProfileData(
        membershipId: json['membershipId']?.toString(),
        name: json['name'] as String?,
        initials: json['initials'] as String?,
        avatarUrl: json['avatarUrl'] as String?,
        role: json['role'] as String?,
        companyName: json['companyName'] as String?,
        since: json['since'] as String?,
        backgroundChecked: json['backgroundChecked'] as bool?,
        visitsToYourPool: (json['visitsToYourPool'] as num?)?.toInt(),
        lastVisit: json['lastVisit'] is Map<String, dynamic>
            ? LastVisitModel.fromJson(json['lastVisit'])
            : null,
        vehicle: json['vehicle'] is Map<String, dynamic>
            ? VehicleModel.fromJson(json['vehicle'])
            : null,
        alsoCovers: json['alsoCovers'] is List
            ? (json['alsoCovers'] as List)
            .map((i) => AlsoCoversModel.fromJson(i))
            .toList()
            : [],
        messageNote: json['messageNote'] as String?,
      );

  String get formattedSince {
    if (since == null || since!.isEmpty) return '';
    try {
      final dt = DateTime.parse(since!).toLocal();
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return since!;
    }
  }

  String get roleSubtitle {
    final parts = <String>[];
    if (role != null && role!.isNotEmpty) parts.add(role!);
    if (companyName != null && companyName!.isNotEmpty) parts.add(companyName!);
    return parts.join(' · ');
  }

  String get experienceText {
    final comp = companyName ?? '';
    final formattedDate = formattedSince;
    final bgCheck = backgroundChecked == true ? ' · background checked' : '';

    if (comp.isNotEmpty && formattedDate.isNotEmpty) {
      return 'With $comp since $formattedDate$bgCheck';
    } else if (formattedDate.isNotEmpty) {
      return 'Since $formattedDate$bgCheck';
    }
    return bgCheck.startsWith(' · ') ? bgCheck.substring(3) : bgCheck;
  }
}

class LastVisitModel {
  final String? visitId;
  final String? completedAt;

  LastVisitModel({this.visitId, this.completedAt});

  factory LastVisitModel.fromJson(Map<String, dynamic> json) => LastVisitModel(
    visitId: json['visitId']?.toString(),
    completedAt: json['completedAt'] as String?,
  );

  String get formattedDate {
    if (completedAt == null || completedAt!.isEmpty) return '';
    try {
      final dt = DateTime.parse(completedAt!).toLocal();
      final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${days[dt.weekday - 1]} ${dt.day} ${months[dt.month - 1]}';
    } catch (_) {
      return completedAt!;
    }
  }
}

class VehicleModel {
  final String? make;
  final String? model;
  final String? color;
  final String? licensePlate;
  final String? summaryText;

  VehicleModel({
    this.make,
    this.model,
    this.color,
    this.licensePlate,
    this.summaryText,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) => VehicleModel(
    make: json['make'] as String?,
    model: json['model'] as String?,
    color: json['color'] as String?,
    licensePlate: json['licensePlate'] as String?,
    summaryText: json['summaryText'] as String?,
  );

  String get displayVehicleInfo {
    if (summaryText != null && summaryText!.isNotEmpty) return summaryText!;
    final parts = <String>[];
    final carDesc = [color, make, model].where((e) => e != null && e.isNotEmpty).join(' ');
    if (carDesc.isNotEmpty) parts.add(carDesc);
    if (licensePlate != null && licensePlate!.isNotEmpty) parts.add(licensePlate!);
    return parts.join(' · ');
  }
}

class AlsoCoversModel {
  final String? membershipId;
  final String? name;
  final int? visits;
  final String? note;

  AlsoCoversModel({this.membershipId, this.name, this.visits, this.note});

  factory AlsoCoversModel.fromJson(Map<String, dynamic> json) => AlsoCoversModel(
    membershipId: json['membershipId']?.toString(),
    name: json['name'] as String?,
    visits: (json['visits'] as num?)?.toInt(),
    note: json['note'] as String?,
  );

  String get subtitleText {
    final parts = <String>[];
    if (note != null && note!.isNotEmpty) parts.add(note!);
    if (visits != null && visits! > 0) {
      parts.add('$visits visit${visits == 1 ? '' : 's'}');
    }
    return parts.join(' · ');
  }
}*/