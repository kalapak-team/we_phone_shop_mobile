import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  });

  Future<AuthResponseModel> register({
    required String fullName,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
  });

  Future<void> logout();

  Future<void> verifyOtp({required String phone, required String otp});

  Future<void> resendOtp({required String phone});

  Future<void> forgotPassword({required String email});

  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  });

  Future<AuthResponseModel> socialLogin({
    required String provider,
    required String accessToken,
  });

  Future<UserModel> getCurrentUser();

  Future<UserModel> updateProfile(Map<String, dynamic> data);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    return AuthResponseModel.fromJson(response.data['data']);
  }

  @override
  Future<AuthResponseModel> register({
    required String fullName,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
  }) async {
    final response = await apiClient.post(
      ApiConstants.register,
      data: {
        'full_name': fullName,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        if (phone != null) 'phone': phone,
      },
    );
    return AuthResponseModel.fromJson(response.data['data']);
  }

  @override
  Future<void> logout() async {
    await apiClient.post(ApiConstants.logout);
  }

  @override
  Future<void> verifyOtp({required String phone, required String otp}) async {
    await apiClient.post(
      ApiConstants.verifyOtp,
      data: {'phone': phone, 'otp': otp},
    );
  }

  @override
  Future<void> resendOtp({required String phone}) async {
    await apiClient.post(ApiConstants.resendOtp, data: {'phone': phone});
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    await apiClient.post(ApiConstants.forgotPassword, data: {'email': email});
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    await apiClient.post(
      ApiConstants.resetPassword,
      data: {
        'email': email,
        'token': token,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  @override
  Future<AuthResponseModel> socialLogin({
    required String provider,
    required String accessToken,
  }) async {
    final response = await apiClient.post(
      ApiConstants.socialLogin,
      data: {'provider': provider, 'access_token': accessToken},
    );
    return AuthResponseModel.fromJson(response.data['data']);
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await apiClient.get(ApiConstants.profile);
    return UserModel.fromJson(response.data['data']);
  }

  @override
  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    final response = await apiClient.put(
      ApiConstants.updateProfile,
      data: data,
    );
    return UserModel.fromJson(response.data['data']);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    await apiClient.put(
      ApiConstants.changePassword,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      },
    );
  }
}
