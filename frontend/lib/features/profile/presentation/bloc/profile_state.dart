import 'package:equatable/equatable.dart';
import '../../../auth/data/models/user_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserModel user;
  final Map<String, bool> notificationSettings;
  final int orderCount;
  final int wishlistCount;
  final int reviewCount;
  final double loyaltyPoints;

  const ProfileLoaded({
    required this.user,
    this.notificationSettings = const {
      'push': true,
      'email': true,
      'sms': false,
      'promotions': true,
      'orderUpdates': true,
    },
    this.orderCount = 0,
    this.wishlistCount = 0,
    this.reviewCount = 0,
    this.loyaltyPoints = 0,
  });

  ProfileLoaded copyWith({
    UserModel? user,
    Map<String, bool>? notificationSettings,
    int? orderCount,
    int? wishlistCount,
    int? reviewCount,
    double? loyaltyPoints,
  }) {
    return ProfileLoaded(
      user: user ?? this.user,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      orderCount: orderCount ?? this.orderCount,
      wishlistCount: wishlistCount ?? this.wishlistCount,
      reviewCount: reviewCount ?? this.reviewCount,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
    );
  }

  @override
  List<Object?> get props => [
    user,
    notificationSettings,
    orderCount,
    wishlistCount,
    reviewCount,
    loyaltyPoints,
  ];
}

class ProfileUpdateSuccess extends ProfileState {
  final String message;
  const ProfileUpdateSuccess({required this.message});
  @override
  List<Object?> get props => [message];
}

class ProfilePasswordChanged extends ProfileState {
  final String message;
  const ProfilePasswordChanged({required this.message});
  @override
  List<Object?> get props => [message];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError({required this.message});
  @override
  List<Object?> get props => [message];
}

class ProfileLoggedOut extends ProfileState {}
