import 'package:dio/dio.dart';
import '../models/invitation_model.dart';

class InvitationsRemoteDataSource {
  final Dio dio;
  InvitationsRemoteDataSource(this.dio);

  Future<List<InvitationModel>> fetchInvitations() async {
    final res = await dio.get('/members/invitations');
    final data = res.data;

    if (data is List) {
      return data
          .map((e) => InvitationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return [];
  }
  Future<String> acceptInvitation(String memberId) async {
    final res = await dio.put('/members/invitations/$memberId/accept');
    final data = res.data;
    if (data is Map && data['message'] != null) return data['message'].toString();
    return 'Đã chấp nhận lời mời';
  }

  Future<String> rejectInvitation(String memberId) async {
    final res = await dio.put('/members/invitations/$memberId/reject');
    final data = res.data;
    if (data is Map && data['message'] != null) return data['message'].toString();
    return 'Đã từ chối lời mời';
  }

}
