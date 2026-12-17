class CustomerProfileEntity {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String? avatarUrl;

  const CustomerProfileEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl,
  });
}