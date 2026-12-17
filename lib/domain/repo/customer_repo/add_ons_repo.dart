import '../../../core/error/result.dart';
import '../../model/customer_model/add_on_checkout_model.dart';
import '../../model/customer_model/add_ons_model.dart';

abstract class AddOnsRepo {
  Future<Result<AddOnsResModel>> getAddOns();

  Future<Result<AddOnDetailResModel>> getAddOnDetail({
    required String id,
  });

  Future<Result<AddOnQuoteResModel>> quoteAddOn({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  });

  Future<Result<AddOnOrderResModel>> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  });

  Future<Result<CancelAddOnOrderResModel>> cancelAddOnOrder({
    required String workOrderId,
    String? idempotencyKey,
  });
}