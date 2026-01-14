import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthInterceptor extends QueuedInterceptorsWrapper {
  final FlutterSecureStorage storage;
  final Dio dio;        // Dio chính để retry request
  final Dio refreshDio; // Dio riêng để gọi refresh (KHÔNG gắn interceptor)

  AuthInterceptor({
    required this.storage,
    required this.dio,
    required this.refreshDio,
  });

  // Single-flight: chỉ refresh 1 lần tại 1 thời điểm
  Future<String?>? _refreshing;

  static const _kAccess = 'access_token';
  static const _kType = 'token_type';
  static const _kRefresh = 'refresh_token';

  Future<void> _saveTokens(Map<String, dynamic> data) async {
    final access = data['access_token']?.toString();
    final type = data['token_type']?.toString();
    final refresh = data['refresh_token']?.toString();

    if (access != null && access.isNotEmpty) {
      await storage.write(key: _kAccess, value: access);
    }
    if (type != null && type.isNotEmpty) {
      await storage.write(key: _kType, value: type);
    }
    // có backend refresh trả refresh_token mới, có backend không trả -> chỉ lưu nếu có
    if (refresh != null && refresh.isNotEmpty) {
      await storage.write(key: _kRefresh, value: refresh);
    }
  }

  bool _isRefreshRequest(RequestOptions req) {
    return req.path.contains('/users/refresh'); // đổi nếu endpoint khác
  }

  Future<String?> _refreshAccessTokenSingleFlight() {
    // nếu đang refresh, các request khác chỉ await kết quả
    return _refreshing ??= _refreshAccessToken().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<String?> _refreshAccessToken() async {
    final refresh = await storage.read(key: 'refresh_token');
    if (refresh == null || refresh.isEmpty) return null;

    final res = await refreshDio.post(
      '/users/refresh',
      queryParameters: {'refresh_token': refresh},
      options: Options(contentType: Headers.jsonContentType),
    );

    final data = Map<String, dynamic>.from(res.data as Map);
    await _saveTokens(data);

    return data['access_token']?.toString();
  }



  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final token = await storage.read(key: _kAccess);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (_) {}

    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    if (status != 401) return handler.next(err);

    final req = err.requestOptions;

    // tránh vòng lặp vô hạn
    if (req.extra['__retried'] == true) return handler.next(err);

    // nếu chính refresh bị 401 thì chịu (refresh token hết hạn)
    if (_isRefreshRequest(req)) return handler.next(err);

    try {
      final newAccessToken = await _refreshAccessTokenSingleFlight();
      if (newAccessToken == null || newAccessToken.isEmpty) {
        return handler.next(err); // không refresh được
      }

      // retry request cũ với token mới
      req.extra['__retried'] = true;
      req.headers['Authorization'] = 'Bearer $newAccessToken';

      final response = await dio.fetch(req);
      return handler.resolve(response);
    } catch (_) {
      // refresh fail -> để app xử lý logout/đá về login ở tầng UI
      return handler.next(err);
    }
  }
}
