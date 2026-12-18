import 'package:dio/dio.dart';
import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import '../../../domain/model/customer_model/customer_invoices_model.dart';
import '../../../domain/model/customer_model/customer_licence_model.dart';
import '../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../domain/model/customer_model/customer_profile_model.dart';
import '../../../domain/model/customer_model/delete_account_model.dart';
import '../../../domain/model/customer_model/invoice_detail_model.dart';
import '../../../domain/model/customer_model/customer_legal_documents_model.dart';
import '../../../domain/model/customer_model/logout_model.dart';
import '../../../domain/model/customer_model/service_status_model.dart';
import '../../../domain/model/customer_model/switch_company_model.dart';
import '../../../domain/model/customer_model/technician_profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<CustomerProfileResModel> getCustomerProfile();
  Future<CustomerPlanResModel> getCustomerPlan();
  Future<CustomerInvoicesResModel> getCustomerInvoices();
  Future<LogoutResModel> logoutUser({required String refreshToken, String? idempotencyKey});
  Future<ServiceStatusResModel> getServiceStatus();
  Future<CustomerLicenceResModel> getCustomerLicence();
  Future<TechnicianProfileResModel> getTechnicianProfile({required String id});
  Future<SwitchCompanyResModel> switchCompany({required String companyId, String? idempotencyKey});
  Future<InvoiceDetailResModel> getInvoiceDetail({required String id});
  Future<List<int>> downloadInvoicePdf({required String id});
  Future<CustomerLegalDocumentsResModel> getLegalDocuments();
  Future<CustomerLegalDocumentResModel> getLegalDocument({required String id,});
  Future<DeleteAccountResModel> deleteAccount({required String idempotencyKey});
}

class ProfileRemoteDataSourceImpl with ApiCaller implements ProfileRemoteDataSource {
  @override
  Future<CustomerProfileResModel> getCustomerProfile() async {
    var data = await execute(apiCaller.get(url: api_constants.customerProfile));
    return CustomerProfileResModel.fromJson(data);
  }

  @override
  Future<CustomerPlanResModel> getCustomerPlan() async {
    var data = await execute(apiCaller.get(url: api_constants.customerPlan));
    return CustomerPlanResModel.fromJson(data);
  }

  @override
  Future<CustomerInvoicesResModel> getCustomerInvoices() async {
    var data = await execute(apiCaller.get(url: api_constants.customerInvoices));
    return CustomerInvoicesResModel.fromJson(data);
  }

  @override
  Future<LogoutResModel> logoutUser({required String refreshToken, String? idempotencyKey}) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(url: api_constants.logout, data: {'refreshToken': refreshToken}, options: options),
    );
    return LogoutResModel.fromJson(data);
  }

  @override
  Future<ServiceStatusResModel> getServiceStatus() async {
    var data = await execute(apiCaller.get(url: api_constants.customerServiceStatus));
    return ServiceStatusResModel.fromJson(data);
  }

  @override
  Future<CustomerLicenceResModel> getCustomerLicence() async {
    var data = await execute(apiCaller.get(url: api_constants.customerLicence));
    return CustomerLicenceResModel.fromJson(data);
  }

  @override
  Future<TechnicianProfileResModel> getTechnicianProfile({required String id}) async {
    var data = await execute(apiCaller.get(url: '${api_constants.customerTechnician}/$id'));
    return TechnicianProfileResModel.fromJson(data);
  }

  @override
  Future<SwitchCompanyResModel> switchCompany({required String companyId, String? idempotencyKey}) async {
    final key = (idempotencyKey != null && idempotencyKey.isNotEmpty)
        ? idempotencyKey
        : 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: api_constants.customerSwitchCompany,
        data: {'companyId': companyId},
        options: options,
      ),
    );
    return SwitchCompanyResModel.fromJson(data);
  }

  @override
  Future<InvoiceDetailResModel> getInvoiceDetail({required String id}) async {
    var data = await execute(apiCaller.get(url: '${api_constants.customerInvoices}/$id'));
    return InvoiceDetailResModel.fromJson(data);
  }

  @override
  Future<List<int>> downloadInvoicePdf({required String id}) async {
    var data = await execute(
      apiCaller.get(
        url: '${api_constants.customerInvoices}/$id/pdf',
        options: Options(responseType: ResponseType.bytes),
      ),
    );
    return List<int>.from(data);
  }

  @override
  Future<CustomerLegalDocumentsResModel> getLegalDocuments() async {
    final data = await execute(
      apiCaller.get(
        url: api_constants.customerLegalDocuments,
        //options: option,
      ),
    );

    return CustomerLegalDocumentsResModel.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  @override
  Future<CustomerLegalDocumentResModel> getLegalDocument({
    required String id,
  }) async {
    final data = await execute(
      apiCaller.get(
        url: '${api_constants.customerLegalDocuments}/'
            '${Uri.encodeComponent(id)}',
        //options: _platformOptions,
      ),
    );

    return CustomerLegalDocumentResModel.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  @override
  Future<DeleteAccountResModel> deleteAccount({required String idempotencyKey}) async {
    final options = Options(headers: {'Idempotency-Key': idempotencyKey});
    var data = await execute(
      apiCaller.delete(
        url: api_constants.customerAccount,
        data: <String, dynamic>{},
        options: options,
      ),
    );
    return DeleteAccountResModel.fromJson(Map<String, dynamic>.from(data as Map));
  }
}