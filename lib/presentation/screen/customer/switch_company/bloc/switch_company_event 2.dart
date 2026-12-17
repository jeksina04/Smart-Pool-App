abstract class SwitchCompanyEvent {}

class FetchCompaniesEvent extends SwitchCompanyEvent {}

class SwitchCompanySubmitEvent extends SwitchCompanyEvent {
  final String companyId;
  final String? idempotencyKey;

  SwitchCompanySubmitEvent(this.companyId, {this.idempotencyKey});
}