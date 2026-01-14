import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_interceptor.dart';

class DioClient {
  DioClient._();

  static Dio? _dio;

  static Dio get instance {
    if (_dio != null) return _dio!;

    final options = BaseOptions(
      baseUrl: 'https://backend-smart-home.onrender.com',
      // baseUrl: 'http://10.0.2.2:8000',
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    );

    final dio = Dio(options);

    // Dio riêng để refresh: KHÔNG add AuthInterceptor vào đây
    final refreshDio = Dio(options);

    dio.interceptors.add(
      AuthInterceptor(
        storage: const FlutterSecureStorage(),
        dio: dio,
        refreshDio: refreshDio,
      ),
    );

    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
      ),
    );

    _dio = dio;
    return _dio!;
  }
}
