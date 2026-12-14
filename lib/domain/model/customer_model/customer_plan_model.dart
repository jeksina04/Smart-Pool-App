// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'customer_plan_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CustomerPlanResModel {
  final bool? success;
  final String? message;
  final CustomerPlanData? data;

  CustomerPlanResModel({this.success, this.message, this.data});

  factory CustomerPlanResModel.fromJson(Map<String, dynamic> json) => _$CustomerPlanResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerPlanResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerPlanData {
  final List<ContractPlanModel>? plans;
  final List<dynamic>? availablePlans;
  final String? changePolicy;
  final int? cancellationNoticeDays;

  CustomerPlanData({
    this.plans,
    this.availablePlans,
    this.changePolicy,
    this.cancellationNoticeDays,
  });

  factory CustomerPlanData.fromJson(Map<String, dynamic> json) => _$CustomerPlanDataFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerPlanDataToJson(this);

  String get activePlanName {
    if (plans == null || plans!.isEmpty) return 'Standard plan';
    final p = plans!.first;
    return p.displayName;
  }
}

@JsonSerializable(explicitToJson: true)
class ContractPlanModel {
  final String? contractId;
  final String? poolId;
  final String? poolName;
  final String? serviceType;
  final PlanDetailsModel? plan;
  final String? frequency;
  final String? serviceDay;
  final int? rateInCents;
  final String? status;
  final String? since;
  final String? nextVisitDate;

  ContractPlanModel({
    this.contractId,
    this.poolId,
    this.poolName,
    this.serviceType,
    this.plan,
    this.frequency,
    this.serviceDay,
    this.rateInCents,
    this.status,
    this.since,
    this.nextVisitDate,
  });

  factory ContractPlanModel.fromJson(Map<String, dynamic> json) => _$ContractPlanModelFromJson(json);
  Map<String, dynamic> toJson() => _$ContractPlanModelToJson(this);

  String get displayName {
    if (plan?.name != null && plan!.name!.isNotEmpty) {
      return '${plan!.name!} plan';
    }
    if (serviceType != null && serviceType!.isNotEmpty) {
      final name = serviceType!
          .replaceAll('_', ' ')
          .split(' ')
          .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
          .join(' ');
      return '$name plan';
    }
    return 'Standard plan';
  }
}

@JsonSerializable(explicitToJson: true)
class PlanDetailsModel {
  final String? id;
  final String? name;
  final String? description;
  final String? frequency;
  final int? monthlyPriceInCents;
  final bool? isActive;
  final int? sortOrder;

  PlanDetailsModel({
    this.id,
    this.name,
    this.description,
    this.frequency,
    this.monthlyPriceInCents,
    this.isActive,
    this.sortOrder,
  });

  factory PlanDetailsModel.fromJson(Map<String, dynamic> json) => _$PlanDetailsModelFromJson(json);
  Map<String, dynamic> toJson() => _$PlanDetailsModelToJson(this);
}

/*class CustomerPlanResModel {
  final bool? success;
  final String? message;
  final CustomerPlanData? data;

  CustomerPlanResModel({this.success, this.message, this.data});

  factory CustomerPlanResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return CustomerPlanResModel();
    return CustomerPlanResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? CustomerPlanData.fromJson(json['data'])
          : null,
    );
  }
}

class CustomerPlanData {
  final List<ContractPlanModel>? plans;
  final List<dynamic>? availablePlans;
  final String? changePolicy;
  final int? cancellationNoticeDays;

  CustomerPlanData({
    this.plans,
    this.availablePlans,
    this.changePolicy,
    this.cancellationNoticeDays,
  });

  factory CustomerPlanData.fromJson(Map<String, dynamic> json) {
    return CustomerPlanData(
      plans: json['plans'] is List
          ? (json['plans'] as List).map((i) => ContractPlanModel.fromJson(i)).toList()
          : [],
      availablePlans: json['availablePlans'] as List<dynamic>?,
      changePolicy: json['changePolicy'] as String?,
      cancellationNoticeDays: (json['cancellationNoticeDays'] as num?)?.toInt(),
    );
  }

  String get activePlanName {
    if (plans == null || plans!.isEmpty) return 'Standard plan';
    final p = plans!.first;
    return p.displayName;
  }
}

class ContractPlanModel {
  final String? contractId;
  final String? poolId;
  final String? poolName;
  final String? serviceType;
  final PlanDetailsModel? plan;
  final String? frequency;
  final String? serviceDay;
  final int? rateInCents;
  final String? status;
  final String? since;
  final String? nextVisitDate;

  ContractPlanModel({
    this.contractId,
    this.poolId,
    this.poolName,
    this.serviceType,
    this.plan,
    this.frequency,
    this.serviceDay,
    this.rateInCents,
    this.status,
    this.since,
    this.nextVisitDate,
  });

  factory ContractPlanModel.fromJson(Map<String, dynamic> json) {
    return ContractPlanModel(
      contractId: json['contractId']?.toString(),
      poolId: json['poolId']?.toString(),
      poolName: json['poolName'] as String?,
      serviceType: json['serviceType'] as String?,
      plan: json['plan'] is Map<String, dynamic>
          ? PlanDetailsModel.fromJson(json['plan'])
          : null,
      frequency: json['frequency'] as String?,
      serviceDay: json['serviceDay'] as String?,
      rateInCents: (json['rateInCents'] as num?)?.toInt(),
      status: json['status'] as String?,
      since: json['since'] as String?,
      nextVisitDate: json['nextVisitDate'] as String?,
    );
  }

  String get displayName {
    if (plan?.name != null && plan!.name!.isNotEmpty) {
      return '${plan!.name!} plan';
    }
    if (serviceType != null && serviceType!.isNotEmpty) {
      final name = serviceType!
          .replaceAll('_', ' ')
          .split(' ')
          .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
          .join(' ');
      return '$name plan';
    }
    return 'Standard plan';
  }
}

class PlanDetailsModel {
  final String? id;
  final String? name;
  final String? description;
  final String? frequency;
  final int? monthlyPriceInCents;
  final bool? isActive;
  final int? sortOrder;

  PlanDetailsModel({
    this.id,
    this.name,
    this.description,
    this.frequency,
    this.monthlyPriceInCents,
    this.isActive,
    this.sortOrder,
  });

  factory PlanDetailsModel.fromJson(Map<String, dynamic> json) => PlanDetailsModel(
    id: json['id']?.toString(),
    name: json['name'] as String?,
    description: json['description'] as String?,
    frequency: json['frequency'] as String?,
    monthlyPriceInCents: (json['monthlyPriceInCents'] as num?)?.toInt(),
    isActive: json['isActive'] as bool?,
    sortOrder: (json['sortOrder'] as num?)?.toInt(),
  );
}*/