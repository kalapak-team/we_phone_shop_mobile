import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String fullName;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String? phone;

  const AuthRegisterRequested({
    required this.fullName,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    this.phone,
  });

  @override
  List<Object?> get props => [
    fullName,
    email,
    password,
    passwordConfirmation,
    phone,
  ];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthCheckRequested extends AuthEvent {}

class AuthOtpVerifyRequested extends AuthEvent {
  final String phone;
  final String otp;

  const AuthOtpVerifyRequested({required this.phone, required this.otp});

  @override
  List<Object?> get props => [phone, otp];
}

class AuthResendOtpRequested extends AuthEvent {
  final String phone;

  const AuthResendOtpRequested({required this.phone});

  @override
  List<Object?> get props => [phone];
}

class AuthForgotPasswordRequested extends AuthEvent {
  final String email;

  const AuthForgotPasswordRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

class AuthResetPasswordRequested extends AuthEvent {
  final String email;
  final String token;
  final String password;
  final String passwordConfirmation;

  const AuthResetPasswordRequested({
    required this.email,
    required this.token,
    required this.password,
    required this.passwordConfirmation,
  });

  @override
  List<Object?> get props => [email, token, password, passwordConfirmation];
}
