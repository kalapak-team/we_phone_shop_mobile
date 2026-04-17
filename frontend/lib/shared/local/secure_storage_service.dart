import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/storage_keys.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({required FlutterSecureStorage storage})
    : _storage = storage;

  Future<void> saveToken(String token) =>
      _storage.write(key: StorageKeys.accessToken, value: token);

  Future<String?> getToken() => _storage.read(key: StorageKeys.accessToken);

  Future<void> deleteToken() => _storage.delete(key: StorageKeys.accessToken);

  Future<void> saveUserId(String userId) =>
      _storage.write(key: StorageKeys.userId, value: userId);

  Future<String?> getUserId() => _storage.read(key: StorageKeys.userId);

  Future<void> saveUserRole(String role) =>
      _storage.write(key: StorageKeys.userRole, value: role);

  Future<String?> getUserRole() => _storage.read(key: StorageKeys.userRole);

  Future<void> saveRole(String role) =>
      _storage.write(key: StorageKeys.userRole, value: role);

  Future<String?> getRole() => _storage.read(key: StorageKeys.userRole);

  Future<void> clearAll() => _storage.deleteAll();
}
