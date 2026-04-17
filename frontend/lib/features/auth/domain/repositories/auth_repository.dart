import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> register({
    required String fullName,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, void>> verifyOtp({
    required String phone,
    required String otp,
  });

  Future<Either<Failure, void>> resendOtp({required String phone});

  Future<Either<Failure, void>> forgotPassword({required String email});

  Future<Either<Failure, void>> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  });

  Future<Either<Failure, UserEntity>> socialLogin({
    required String provider,
    required String accessToken,
  });

  Future<Either<Failure, UserEntity>> getCurrentUser();

  Future<Either<Failure, UserEntity>> updateProfile({
    String? fullName,
    String? phone,
    String? address,
    String? city,
    String? province,
  });

  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  });

  Future<bool> isLoggedIn();
}
