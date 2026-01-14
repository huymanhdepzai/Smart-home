import 'package:dio/dio.dart';

import '../models/member_model.dart';

class MembersRemoteDataSource {
  final Dio dio;
  MembersRemoteDataSource(this.dio);

  Future<List<MemberModel>> getMembers(String houseId) async {
    final res = await dio.get('/members/$houseId');

    final data = res.data;

    if (data is List) {
      return data
          .map((e) => MemberModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    return [];
  }
  Future<void> updateRole({
    required String memberId,
    required String houseId,
    required String role,
  }) async {
    await dio.put(
      '/members/$memberId/role',
      data: {'houseId': houseId, 'role': role},
    );
  }

  Future<void> deleteMember({
    required String memberId,
  }) async {
    await dio.delete('/members/$memberId');
  }

  Future<void> leaveHouse({required String houseId}) async {
    await dio.delete('/members/leave/$houseId');
  }

  Future<void> invite({
    required String houseId,
    required String email,
    required String role,
  }) async {
    try {
      await dio.post('/members/invite', data: {
        'houseId': houseId,
        'email': email,
        'role': role,
      });
    } on DioException catch (e) {
      final data = e.response?.data;

      String msg = 'Thêm thành viên thất bại';
      if (data is Map) {
        msg = (data['detail'] ?? data['message'] ?? msg).toString();
      } else if (data is String && data.isNotEmpty) {
        msg = data;
      } else if (e.message != null) {
        msg = e.message!;
      }

      throw msg;
    } catch (e) {
      throw 'Thêm thành viên thất bại';
    }
  }
}
