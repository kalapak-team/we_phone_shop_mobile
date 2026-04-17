import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  final Logger _logger = Logger();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e('API Error: ${err.message}', error: err);

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw const NetworkException(message: 'Connection timeout');
      case DioExceptionType.connectionError:
        throw const NetworkException(message: 'No internet connection');
      case DioExceptionType.badResponse:
        _handleBadResponse(err.response);
        break;
      default:
        throw ServerException(message: err.message ?? 'Unknown error occurred');
    }

    handler.next(err);
  }

  void _handleBadResponse(Response? response) {
    if (response == null) {
      throw const ServerException(message: 'No response from server');
    }

    final statusCode = response.statusCode;
    final data = response.data;
    final message = data is Map ? data['message'] ?? 'Error' : 'Error';

    switch (statusCode) {
      case 401:
        throw UnauthorizedException(message: message);
      case 403:
        throw ServerException(message: 'Forbidden: $message', statusCode: 403);
      case 404:
        throw ServerException(message: 'Not found: $message', statusCode: 404);
      case 422:
        final errors = data is Map ? data['errors'] : null;
        throw ValidationException(
          message: message,
          errors: errors is Map<String, dynamic> ? errors : null,
        );
      case 500:
        throw const ServerException(
          message: 'Internal server error',
          statusCode: 500,
        );
      default:
        throw ServerException(message: message, statusCode: statusCode);
    }
  }
}
