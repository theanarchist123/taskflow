import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:taskflow/core/errors/failures.dart';

@lazySingleton
class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://jsonplaceholder.typicode.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    _dio.interceptors.addAll([
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => print('[DioClient] $obj'),
      ),
      _ErrorInterceptor(),
    ]);
  }

  Dio get dio => _dio;
}

class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String msg;
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      msg = 'Connection timed out. Please check your internet.';
    } else if (err.type == DioExceptionType.connectionError) {
      msg = 'No internet connection.';
    } else {
      msg = err.response?.statusMessage ?? 'Something went wrong.';
    }
    handler.reject(DioException(
      requestOptions: err.requestOptions,
      error: NetworkFailure(msg),
      message: msg,
    ));
  }
}
