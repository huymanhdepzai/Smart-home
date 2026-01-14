import 'package:dio/dio.dart';

class DevicesApi {
  final Dio dio;
  DevicesApi(this.dio);

  Future<String?> getDeviceIdByRoom({required String roomId}) async {
    final res = await dio.get('/devices/room/$roomId');
    final data = res.data;

    if (data is List) {
      if (data.isEmpty) return null;

      final first = data.first;
      if (first is Map) {
        final deviceId = first['_id']?.toString();
        if (deviceId != null && deviceId.isNotEmpty) return deviceId;

        final id = first['_id']?.toString(); // fallback
        if (id != null && id.isNotEmpty) return id;
      }
    }

    // Nếu backend bạn trả kiểu khác thì chỉnh ở đây.
    return null;
  }


  Future<String> createDevice({
    required String houseId,
    required String roomId,
    required String name,
  }) async {
    final res = await dio.post(
      '/devices/',
      data: {'houseId': houseId, 'roomId': roomId, 'name': name},
    );

    final data = res.data;
    final deviceId = (data is Map) ? data['deviceId']?.toString() : null;

    if (deviceId == null || deviceId.isEmpty) {
      throw Exception('createDevice: thiếu deviceId trong response');
    }
    return deviceId;
  }

  Future<void> createEndpoint({
    required String deviceId,
    required int id, // 0..1
    required String name,
    String type = 'SWITCH',
  }) async {
    if (id < 0 || id > 1) {
      throw Exception('Endpoint id chỉ được 0..1');
    }

    await dio.post(
      '/devices/$deviceId/endpoints',
      data: {'id': id, 'name': name, 'type': type},
    );
  }
}
