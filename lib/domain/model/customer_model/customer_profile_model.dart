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