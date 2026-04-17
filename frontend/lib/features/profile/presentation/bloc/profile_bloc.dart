import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/models/user_model.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  UserModel _currentUser = const UserModel(
    id: '',
    fullName: '',
    email: '',
    phone: null,
    avatar: null,
    role: 'customer',
    isVerified: false,
    isActive: true,
    address: null,
    city: null,
    province: null,
    createdAt: null,
  );

  Map<String, bool> _notificationSettings = {
    'push': true,
    'email': true,
    'sms': false,
    'promotions': true,
    'orderUpdates': true,
  };

  ProfileBloc() : super(ProfileInitial()) {
    on<ProfileLoadRequested>(_onLoad);
    on<ProfileUpdateRequested>(_onUpdate);
    on<ProfileChangePasswordRequested>(_onChangePassword);
    on<ProfileToggleNotification>(_onToggleNotification);
    on<ProfileLogoutRequested>(_onLogout);
  }

  void _onLoad(ProfileLoadRequested event, Emitter<ProfileState> emit) {
    if (event.user != null) {
      _currentUser = event.user!;
    }
    emit(
      ProfileLoaded(
        user: _currentUser,
        notificationSettings: Map.from(_notificationSettings),
        orderCount: 12,
        wishlistCount: 6,
        reviewCount: 8,
        loyaltyPoints: 2450,
      ),
    );
  }

  void _onUpdate(ProfileUpdateRequested event, Emitter<ProfileState> emit) {
    _currentUser = UserModel(
      id: _currentUser.id,
      fullName: event.fullName ?? _currentUser.fullName,
      email: event.email ?? _currentUser.email,
      phone: event.phone ?? _currentUser.phone,
      avatar: event.avatar ?? _currentUser.avatar,
      role: _currentUser.role,
      isVerified: _currentUser.isVerified,
      isActive: _currentUser.isActive,
      address: event.address ?? _currentUser.address,
      city: event.city ?? _currentUser.city,
      province: event.province ?? _currentUser.province,
      createdAt: _currentUser.createdAt,
    );

    emit(const ProfileUpdateSuccess(message: 'Profile updated successfully'));
    emit(
      ProfileLoaded(
        user: _currentUser,
        notificationSettings: Map.from(_notificationSettings),
        orderCount: 12,
        wishlistCount: 6,
        reviewCount: 8,
        loyaltyPoints: 2450,
      ),
    );
  }

  void _onChangePassword(
    ProfileChangePasswordRequested event,
    Emitter<ProfileState> emit,
  ) {
    emit(
      const ProfilePasswordChanged(message: 'Password changed successfully'),
    );
    emit(
      ProfileLoaded(
        user: _currentUser,
        notificationSettings: Map.from(_notificationSettings),
        orderCount: 12,
        wishlistCount: 6,
        reviewCount: 8,
        loyaltyPoints: 2450,
      ),
    );
  }

  void _onToggleNotification(
    ProfileToggleNotification event,
    Emitter<ProfileState> emit,
  ) {
    _notificationSettings = Map.from(_notificationSettings)
      ..[event.key] = event.value;

    emit(
      ProfileLoaded(
        user: _currentUser,
        notificationSettings: Map.from(_notificationSettings),
        orderCount: 12,
        wishlistCount: 6,
        reviewCount: 8,
        loyaltyPoints: 2450,
      ),
    );
  }

  void _onLogout(ProfileLogoutRequested event, Emitter<ProfileState> emit) {
    emit(ProfileLoggedOut());
  }
}
