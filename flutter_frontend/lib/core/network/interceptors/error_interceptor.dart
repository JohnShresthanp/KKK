import 'package:dio/dio.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode;
    final message = _mapErrorToMessage(err, statusCode);

    final mappedError = DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: err.error,
      message: message,
    );

    handler.next(mappedError);
  }

  String _mapErrorToMessage(DioException err, int? statusCode) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your network.';
      case DioExceptionType.connectionError:
        return 'Unable to connect to server. Please try again.';
      case DioExceptionType.badResponse:
        if (statusCode == 401) return 'Session expired. Please log in again.';
        if (statusCode == 403) return 'You don\'t have permission for this.';
        if (statusCode == 404) return 'Resource not found.';
        if (statusCode == 429) return 'Too many requests. Please slow down.';
        if (statusCode != null && statusCode >= 500) return 'Server error. Please try again later.';
        return err.message ?? 'Something went wrong.';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      default:
        return err.message ?? 'An unexpected error occurred.';
    }
  }
}
