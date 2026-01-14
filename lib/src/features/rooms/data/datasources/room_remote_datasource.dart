import 'package:dio/dio.dart';
import '../models/room_model.dart';

class RoomsRemoteDataSource {
  final Dio dio;
  RoomsRemoteDataSource(this.dio);

  Future<List<RoomModel>> getRoomsByHouseId(String houseId) async {
    final res = await dio.get('/rooms/$houseId');

    final data = res.data;
    if (data is List) {
      return data.map((e) => RoomModel.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  Future<String> createRoom({
    required String houseId,
    required String name,
    required int floor,
  }) async {
    final res = await dio.post('/rooms/', data: {
      'houseId': houseId,
      'name': name,
      'floor': floor,
    });

    final data = res.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    return 'Tạo phòng thành công';
  }

  Future<String> updateRoom({
    required String roomId,
    required String name,
    required int floor,
  }) async {
    final res = await dio.put('/rooms/$roomId', data: {
      'name': name,
      'floor': floor,
    });

    final data = res.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    return 'Cập nhật phòng thành công';
  }

  Future<String> deleteRoom({
    required String roomId,
  }) async {
    final res = await dio.delete('/rooms/$roomId');

    final data = res.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    return 'Xóa phòng thành công';
  }
}
