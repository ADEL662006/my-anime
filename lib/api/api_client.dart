import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioException(DioException e) {
    if (e.response?.data is Map) {
      final data = e.response!.data as Map;
      if (data['errors'] is List && (data['errors'] as List).isNotEmpty) {
        final firstError = (data['errors'] as List).first;
        if (firstError is Map) {
          final detail = firstError['detail']?.toString();
          final title = firstError['title']?.toString();
          if (detail != null && detail.trim().isNotEmpty) {
            return ApiException(detail, statusCode: e.response?.statusCode);
          } else if (title != null && title.trim().isNotEmpty) {
            return ApiException(title, statusCode: e.response?.statusCode);
          }
        }
      }
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException(
          'No internet connection. Check your network and try again.',
        );
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 400) {
          return ApiException(
            'Bad request. Please check your search or filters.',
            statusCode: code,
          );
        } else if (code == 406) {
          return ApiException(
            'Not acceptable: the server does not support the requested format.',
            statusCode: code,
          );
        } else if (code == 404) {
          return ApiException(
            'Requested resource was not found.',
            statusCode: code,
          );
        } else if (code == 429) {
          return ApiException(
            'Too many requests. Please try again later.',
            statusCode: code,
          );
        } else if (code != null && code >= 500 && code < 600) {
          return ApiException(
            'Server error. Please try again later.',
            statusCode: code,
          );
        }
        return ApiException(
          'Unexpected server response ($code).',
          statusCode: code,
        );
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      default:
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static final Dio instance = Dio(
    BaseOptions(
      baseUrl: 'https://kitsu.app/api/edge',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/vnd.api+json',
      },
    ),
  );
}
