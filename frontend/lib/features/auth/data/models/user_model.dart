import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.phone,
    super.avatar,
    required super.role,
    super.isVerified,
    super.isActive,
    super.address,
    super.city,
    super.province,
    super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      role: json['role'] ?? 'customer',
      isVerified: json['is_verified'] ?? false,
      isActive: json['is_active'] ?? true,
      address: json['address'],
      city: json['city'],
      province: json['province'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'role': role,
      'is_verified': isVerified,
      'is_active': isActive,
      'address': address,
      'city': city,
      'province': province,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
