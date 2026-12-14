// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'customer_profile_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CustomerProfileResModel {
  final bool? success;
  final String? message;
  final CustomerProfileData? data;

  CustomerProfileResModel({this.success, this.message, this.data});

  factory CustomerProfileResModel.fromJson(Map<String, dynamic> json) => _$CustomerProfileResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerProfileResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerProfileData {
  final UserProfileModel? profile;
  final ProfileCompanyModel? company;
  final List<PropertyModel>? properties;

  CustomerProfileData({this.profile, this.company, this.properties});

  factory CustomerProfileData.fromJson(Map<String, dynamic> json) => _$CustomerProfileDataFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerProfileDataToJson(this);

  String get fullName {
    final first = profile?.firstName ?? '';
    final last = profile?.lastName ?? '';
    final name = '$first $last'.trim();
    return name.isNotEmpty ? name : 'Customer';
  }

  String get primaryAddress {
    if (properties == null || properties!.isEmpty) return '';
    final p = properties!.first;
    final line1 = p.addressLine1 ?? '';
    final city = p.city ?? '';
    final state = p.state ?? '';
    final parts = [line1, city, state].where((e) => e.isNotEmpty).join(', ');
    return parts;
  }
}

@JsonSerializable(explicitToJson: true)
class UserProfileModel {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phone;
  final String? avatarUrl;

  UserProfileModel({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.avatarUrl,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) => _$UserProfileModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserProfileModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ProfileCompanyModel {
  final String? id;
  final String? name;
  final String? logoUrl;

  ProfileCompanyModel({this.id, this.name, this.logoUrl});

  factory ProfileCompanyModel.fromJson(Map<String, dynamic> json) => _$ProfileCompanyModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProfileCompanyModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PropertyModel {
  final String? id;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? zip;

  PropertyModel({
    this.id,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.zip,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) => _$PropertyModelFromJson(json);
  Map<String, dynamic> toJson() => _$PropertyModelToJson(this);
}

/*class CustomerProfileResModel {
  final bool? success;
  final String? message;
  final CustomerProfileData? data;

  CustomerProfileResModel({this.success, this.message, this.data});

  factory CustomerProfileResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return CustomerProfileResModel();
    return CustomerProfileResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? CustomerProfileData.fromJson(json['data'])
          : null,
    );
  }
}

class CustomerProfileData {
  final UserProfileModel? profile;
  final ProfileCompanyModel? company;
  final List<PropertyModel>? properties;

  CustomerProfileData({this.profile, this.company, this.properties});

  factory CustomerProfileData.fromJson(Map<String, dynamic> json) {
    return CustomerProfileData(
      profile: json['profile'] is Map<String, dynamic>
          ? UserProfileModel.fromJson(json['profile'])
          : null,
      company: json['company'] is Map<String, dynamic>
          ? ProfileCompanyModel.fromJson(json['company'])
          : null,
      properties: json['properties'] is List
          ? (json['properties'] as List).map((i) => PropertyModel.fromJson(i)).toList()
          : [],
    );
  }

  String get fullName {
    final first = profile?.firstName ?? '';
    final last = profile?.lastName ?? '';
    final name = '$first $last'.trim();
    return name.isNotEmpty ? name : 'Customer';
  }

  String get primaryAddress {
    if (properties == null || properties!.isEmpty) return '';
    final p = properties!.first;
    final line1 = p.addressLine1 ?? '';
    final city = p.city ?? '';
    final state = p.state ?? '';
    final parts = [line1, city, state].where((e) => e.isNotEmpty).join(', ');
    return parts;
  }
}

class UserProfileModel {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phone;
  final String? avatarUrl;

  UserProfileModel({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.avatarUrl,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) => UserProfileModel(
    id: json['id']?.toString(),
    firstName: json['firstName'] as String?,
    lastName: json['lastName'] as String?,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
  );
}

class ProfileCompanyModel {
  final String? id;
  final String? name;
  final String? logoUrl;

  ProfileCompanyModel({this.id, this.name, this.logoUrl});

  factory ProfileCompanyModel.fromJson(Map<String, dynamic> json) => ProfileCompanyModel(
    id: json['id']?.toString(),
    name: json['name'] as String?,
    logoUrl: json['logoUrl'] as String?,
  );
}

class PropertyModel {
  final String? id;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? zip;

  PropertyModel({
    this.id,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.zip,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) => PropertyModel(
    id: json['id']?.toString(),
    addressLine1: json['addressLine1'] as String?,
    addressLine2: json['addressLine2'] as String?,
    city: json['city'] as String?,
    state: json['state'] as String?,
    zip: json['zip'] as String?,
  );
}*/