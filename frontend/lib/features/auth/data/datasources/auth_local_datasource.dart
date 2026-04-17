import '../../../../shared/local/secure_storage_service.dart';
import '../models/user_model.dart';
import 'dart:convert';

abstract class AuthLocalDataSource {
  Future<void> cacheToken(String token);
  Future<String?> getToken();
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearCache();
  Future<bool> isLoggedIn();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorageService secureStorage;

  AuthLocalDataSourceImpl({required this.secureStorage});

  @override
  Future<void> cacheToken(String token) => secureStorage.saveToken(token);

  @override
  Future<String?> getToken() => secureStorage.getToken();

  @override
  Future<void> cacheUser(UserModel user) async {
    await secureStorage.saveUserId(user.id);
    await secureStorage.saveRole(user.role);
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final userId = await secureStorage.getUserId();
    if (userId == null) return null;
    return null; // Full user data fetched from remote
  }

  @override
  Future<void> clearCache() => secureStorage.clearAll();

  @override
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
