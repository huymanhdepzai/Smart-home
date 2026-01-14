import 'package:dio/dio.dart';
import '../../../login_screen/models/token_response.dart';
import '../models/register_response.dart';
class AuthRemoteDataSource {
  final Dio dio;
  AuthRemoteDataSource(this.dio);

  Future<TokenResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await dio.post(
        '/users/login',
        data: {
          'username': email,
          'password': password,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      return TokenResponse.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;

      String msg = 'Đăng nhập thất bại';
      if (data is Map) {
        msg = (data['detail'] ?? data['message'] ?? msg).toString();
      } else if (data is String && data.isNotEmpty) {
        msg = data;
      } else if (e.message != null) {
        msg = e.message!;
      }

      throw msg;
    } catch (e) {
      throw 'Đăng nhập thất bại';
    }
  }
  Future<RegisterResponse> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final res = await dio.post(
        '/users/register',
        data: {
          'email': email,
          'password': password,
          'fullName': fullName,
        },
        options: Options(contentType: Headers.jsonContentType),
      );

      return RegisterResponse.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;

      String msg = 'Đăng ký thất bại';
      if (data is Map) {
        msg = (data['detail'] ?? data['message'] ?? msg).toString();
      } else if (data is String && data.isNotEmpty) {
        msg = data;
      } else if (e.message != null) {
        msg = e.message!;
      }

      throw msg;
    } catch (e) {
      throw 'Đăng ký thất bại';
    }
  }
  Future<TokenResponse> refresh({
    required String refreshToken,
  }) async {
    final res = await dio.post(
      '/users/refresh', // TODO: đổi đúng endpoint backend
      data: {
        'refresh_token': refreshToken,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    return TokenResponse.fromJson(res.data as Map<String, dynamic>);
  }
}
