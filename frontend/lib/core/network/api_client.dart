import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/api_constants.dart';
import 'auth_interceptor.dart';
import 'error_interceptor.dart';

class ApiClient {
  late final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  ApiClient({required FlutterSecureStorage secureStorage})
    : _secureStorage = secureStorage {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.devBaseUrl,
        connectTimeout: const Duration(
          milliseconds: ApiConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: ApiConstants.receiveTimeout,
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      AuthInterceptor(secureStorage: _secureStorage),
      ErrorInterceptor(),
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
      ),
    ]);
  }

  Dio get dio => _dio;

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) =>
      _guardDio(() => _dio.get(path, queryParameters: queryParameters));

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) => _guardDio(
    () => _dio.post(path, data: data, queryParameters: queryParameters),
  );

  Future<Response> patch(String path, {dynamic data}) =>
      _guardDio(() => _dio.patch(path, data: data));

  Future<Response> put(String path, {dynamic data}) =>
      _guardDio(() => _dio.put(path, data: data));

  Future<Response> delete(String path, {dynamic data}) =>
      _guardDio(() => _dio.delete(path, data: data));

  Future<Response> upload(String path, {required FormData data}) => _guardDio(
    () => _dio.post(
      path,
      data: data,
      options: Options(contentType: 'multipart/form-data'),
    ),
  );

  /// Unwrap custom exceptions that Dio wraps in DioException(type: unknown).
  Future<Response> _guardDio(Future<Response> Function() fn) async {
    try {
      return await fn();
    } on DioException catch (e) {
      if (e.error is Exception) throw e.error!;
      rethrow;
    }
  }
}
