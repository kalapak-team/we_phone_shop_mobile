import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatar;
  final String role;
  final bool isVerified;
  final bool isActive;
  final String? address;
  final String? city;
  final String? province;
  final DateTime? createdAt;

  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatar,
    required this.role,
    this.isVerified = false,
    this.isActive = true,
    this.address,
    this.city,
    this.province,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    phone,
    avatar,
    role,
    isVerified,
    isActive,
    address,
    city,
    province,
    createdAt,
  ];
}
