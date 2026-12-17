import 'package:dio/dio.dart';
import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/domain/model/customer_model/customer_plan_model.dart';

abstract class MyPlanRemoteDataSource {
  Future<CustomerPlanResModel> getCustomerPlan();

  Future<PlanChangeRequestResModel> requestPlanChange({
    String? desiredPlanId,
    String? desiredFrequency,
    String? notes,
    required String idempotencyKey,
  });
}

class MyPlanRemoteDataSourceImpl
    with ApiCaller
    implements MyPlanRemoteDataSource {

  @override
  Future<CustomerPlanResModel> getCustomerPlan() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerPlan),
    );
    return CustomerPlanResModel.fromJson(data);
  }

  @override
  Future<PlanChangeRequestResModel> requestPlanChange({
    String? desiredPlanId,
    String? desiredFrequency,
    String? notes,
    required String idempotencyKey,
  }) async {
    final body = <String, dynamic>{};
    if (desiredPlanId != null && desiredPlanId.isNotEmpty) {
      body['desiredPlanId'] = desiredPlanId;
    }
    if (desiredFrequency != null && desiredFrequency.isNotEmpty) {
      body['desiredFrequency'] = desiredFrequency;
    }
    if (notes != null && notes.isNotEmpty) {
      body['notes'] = notes;
    }

    final options = Options(headers: {'Idempotency-Key': idempotencyKey});

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerPlan}/change-request',
        data: body,
        options: options,
      ),
    );

    return PlanChangeRequestResModel.fromJson(data);
  }
}