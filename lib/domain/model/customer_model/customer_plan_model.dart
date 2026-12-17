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

  factory CustomerPlanResModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerPlanResModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerPlanResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerPlanData {
  final List<ContractPlanModel>? plans;
  final List<AvailablePlanModel>? availablePlans;
  final String? changePolicy;
  final int? cancellationNoticeDays;

  CustomerPlanData({
    this.plans,
    this.availablePlans,
    this.changePolicy,
    this.cancellationNoticeDays,
  });

  factory CustomerPlanData.fromJson(Map<String, dynamic> json) =>
      _$CustomerPlanDataFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerPlanDataToJson(this);

  String get activePlanName {
    if (plans == null || plans!.isEmpty) return 'Standard plan';
    final p = plans!.first;
    return p.displayName;
  }

  ContractPlanModel? get primaryContract =>
      (plans != null && plans!.isNotEmpty) ? plans!.first : null;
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
  final PlanMonthlyModel? monthly;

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
    this.monthly,
  });

  factory ContractPlanModel.fromJson(Map<String, dynamic> json) =>
      _$ContractPlanModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContractPlanModelToJson(this);

  String get displayName {
    if (plan?.name != null && plan!.name!.isNotEmpty) {
      return plan!.name!;
    }
    if (serviceType != null && serviceType!.isNotEmpty) {
      final name = serviceType!
          .replaceAll('_', ' ')
          .split(' ')
          .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
          .join(' ');
      return name;
    }
    return 'Standard';
  }

  String get formattedPrice {
    final cents = monthly?.payInCents ?? plan?.monthlyPriceInCents ?? rateInCents ?? 0;
    return '\$${(cents / 100.0).toStringAsFixed(0)} / month';
  }

  String get formattedNextVisit {
    if (nextVisitDate == null || nextVisitDate!.isEmpty) return '';
    try {
      final dt = DateTime.parse(nextVisitDate!);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${dt.day} ${months[dt.month - 1]}';
    } catch (_) {
      return nextVisitDate!;
    }
  }

  String get formattedSummary {
    final freq = frequency ?? 'weekly';
    final next = formattedNextVisit;
    final nextText = next.isNotEmpty ? ' · next visit $next' : '';
    return '$formattedPrice · $freq visits$nextText';
  }
}

@JsonSerializable()
class PlanMonthlyModel {
  final int? rateInCents;
  final String? discount;
  final int? amountOffInCents;
  final int? payInCents;

  PlanMonthlyModel({
    this.rateInCents,
    this.discount,
    this.amountOffInCents,
    this.payInCents,
  });

  factory PlanMonthlyModel.fromJson(Map<String, dynamic> json) =>
      _$PlanMonthlyModelFromJson(json);

  Map<String, dynamic> toJson() => _$PlanMonthlyModelToJson(this);
}

@JsonSerializable()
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

  factory PlanDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$PlanDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$PlanDetailsModelToJson(this);
}

@JsonSerializable()
class AvailablePlanModel {
  final String? id;
  final String? name;
  final String? description;
  final String? frequency;
  final int? monthlyPriceInCents;
  final bool? isActive;
  final int? sortOrder;
  final String? discount;
  final int? discountedPriceInCents;

  AvailablePlanModel({
    this.id,
    this.name,
    this.description,
    this.frequency,
    this.monthlyPriceInCents,
    this.isActive,
    this.sortOrder,
    this.discount,
    this.discountedPriceInCents,
  });

  factory AvailablePlanModel.fromJson(Map<String, dynamic> json) =>
      _$AvailablePlanModelFromJson(json);

  Map<String, dynamic> toJson() => _$AvailablePlanModelToJson(this);

  String get formattedPrice {
    final cents = discountedPriceInCents ?? monthlyPriceInCents ?? 0;
    return '\$${(cents / 100.0).toStringAsFixed(0)}/mo';
  }
}

@JsonSerializable(explicitToJson: true)
class PlanChangeRequestResModel {
  final bool? success;
  final String? message;
  final PlanChangeRequestData? data;

  PlanChangeRequestResModel({this.success, this.message, this.data});

  factory PlanChangeRequestResModel.fromJson(Map<String, dynamic> json) =>
      _$PlanChangeRequestResModelFromJson(json);

  Map<String, dynamic> toJson() => _$PlanChangeRequestResModelToJson(this);
}

@JsonSerializable()
class PlanChangeRequestData {
  final String? message;
  final String? kind;
  final bool? supportThreadOpened;
  final String? workOrderId;
  final String? workOrderNumber;
  final String? serviceType;
  final String? status;

  PlanChangeRequestData({
    this.message,
    this.kind,
    this.supportThreadOpened,
    this.workOrderId,
    this.workOrderNumber,
    this.serviceType,
    this.status,
  });

  factory PlanChangeRequestData.fromJson(Map<String, dynamic> json) =>
      _$PlanChangeRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$PlanChangeRequestDataToJson(this);
}

