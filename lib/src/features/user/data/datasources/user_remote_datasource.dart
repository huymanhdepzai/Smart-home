import 'package:dio/dio.dart';
import '../models/user_model.dart';

class UserRemoteDataSource {
  final Dio dio;
  UserRemoteDataSource(this.dio);

  Future<UserModel> getDetail() async {
    final res = await dio.get('/users/detail');
    return UserModel.fromJson(res.data as Map<String, dynamic>);
  }
  Future<void> updateDetail({
    String? phone,
    required String fullName,
    required String passwordHash,
  }) async {
    await dio.put(
      '/users/detail',
      data: {
        'phone': phone,
        'fullName': fullName,
        'passwordHash': passwordHash,
      },
      options: Options(contentType: Headers.jsonContentType),
    );
  }

}
