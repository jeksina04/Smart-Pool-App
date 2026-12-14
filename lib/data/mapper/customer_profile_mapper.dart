import '../../domain/entity/customer_profile.dart';
import '../../domain/model/customer_model/customer_profile_model.dart';

extension CustomerProfileDataMapper on CustomerProfileData {
  CustomerProfileEntity toDomain() {
    return CustomerProfileEntity(
      id: profile?.id ?? '',
      fullName: fullName,
      email: profile?.email ?? '',
      phone: profile?.phone ?? '',
      avatarUrl: profile?.avatarUrl,
    );
  }
}