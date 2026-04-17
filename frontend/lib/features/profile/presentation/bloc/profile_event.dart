import 'package:equatable/equatable.dart';
import '../../../auth/data/models/user_model.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class ProfileLoadRequested extends ProfileEvent {
  final UserModel? user;
  const ProfileLoadRequested({this.user});
  @override
  List<Object?> get props => [user];
}

class ProfileUpdateRequested extends ProfileEvent {
  final String? fullName;
  final String? email;
  final String? phone;
  final String? address;
  final String? city;
  final String? province;
  final String? avatar;

  const ProfileUpdateRequested({
    this.fullName,
    this.email,
    this.phone,
    this.address,
    this.city,
    this.province,
    this.avatar,
  });

  @override
  List<Object?> get props => [
    fullName,
    email,
    phone,
    address,
    city,
    province,
    avatar,
  ];
}

class ProfileChangePasswordRequested extends ProfileEvent {
  final String currentPassword;
  final String newPassword;

  const ProfileChangePasswordRequested({
    required this.currentPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class ProfileToggleNotification extends ProfileEvent {
  final String key;
  final bool value;

  const ProfileToggleNotification({required this.key, required this.value});

  @override
  List<Object?> get props => [key, value];
}

class ProfileLogoutRequested extends ProfileEvent {}
