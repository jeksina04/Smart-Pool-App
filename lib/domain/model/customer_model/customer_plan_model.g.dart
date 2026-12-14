// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_plan_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerPlanResModel _$CustomerPlanResModelFromJson(
        Map<String, dynamic> json) =>
    CustomerPlanResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CustomerPlanData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomerPlanResModelToJson(
        CustomerPlanResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

CustomerPlanData _$CustomerPlanDataFromJson(Map<String, dynamic> json) =>
    CustomerPlanData(
      plans: (json['plans'] as List<dynamic>?)
          ?.map((e) => ContractPlanModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      availablePlans: json['availablePlans'] as List<dynamic>?,
      changePolicy: json['changePolicy'] as String?,
      cancellationNoticeDays: (json['cancellationNoticeDays'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CustomerPlanDataToJson(CustomerPlanData instance) =>
    <String, dynamic>{
      'plans': instance.plans?.map((e) => e.toJson()).toList(),
      'availablePlans': instance.availablePlans,
      'changePolicy': instance.changePolicy,
      'cancellationNoticeDays': instance.cancellationNoticeDays,
    };

ContractPlanModel _$ContractPlanModelFromJson(Map<String, dynamic> json) =>
    ContractPlanModel(
      contractId: json['contractId'] as String?,
      poolId: json['poolId'] as String?,
      poolName: json['poolName'] as String?,
      serviceType: json['serviceType'] as String?,
      plan: json['plan'] == null
          ? null
          : PlanDetailsModel.fromJson(json['plan'] as Map<String, dynamic>),
      frequency: json['frequency'] as String?,
      serviceDay: json['serviceDay'] as String?,
      rateInCents: (json['rateInCents'] as num?)?.toInt(),
      status: json['status'] as String?,
      since: json['since'] as String?,
      nextVisitDate: json['nextVisitDate'] as String?,
    );

Map<String, dynamic> _$ContractPlanModelToJson(ContractPlanModel instance) =>
    <String, dynamic>{
      'contractId': instance.contractId,
      'poolId': instance.poolId,
      'poolName': instance.poolName,
      'serviceType': instance.serviceType,
      'plan': instance.plan?.toJson(),
      'frequency': instance.frequency,
      'serviceDay': instance.serviceDay,
      'rateInCents': instance.rateInCents,
      'status': instance.status,
      'since': instance.since,
      'nextVisitDate': instance.nextVisitDate,
    };

PlanDetailsModel _$PlanDetailsModelFromJson(Map<String, dynamic> json) =>
    PlanDetailsModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      frequency: json['frequency'] as String?,
      monthlyPriceInCents: (json['monthlyPriceInCents'] as num?)?.toInt(),
      isActive: json['isActive'] as bool?,
      sortOrder: (json['sortOrder'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PlanDetailsModelToJson(PlanDetailsModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'frequency': instance.frequency,
      'monthlyPriceInCents': instance.monthlyPriceInCents,
      'isActive': instance.isActive,
      'sortOrder': instance.sortOrder,
    };
