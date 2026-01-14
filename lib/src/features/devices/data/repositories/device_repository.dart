import 'package:dio/dio.dart';
import '../models/device_model.dart';

class DeviceRepository {
  final Dio dio;
  DeviceRepository(this.dio);

  Future<List<DeviceModel>> getDevicesByHouse(String houseId) async {
    final res = await dio.get('/devices/house/$houseId');

    final data = res.data;
    if (data is List) {
      return data
          .map((e) => DeviceModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Invalid response format');
  }
  Future<List<DeviceModel>> getDevicesByRoom(String roomId) async {
    final res = await dio.get('/devices/room/$roomId');
    if (res.data is List) {
      return (res.data as List)
          .map((e) => DeviceModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
  Future<String> createDevice({
    required String houseId,
    required String roomId,
    required String name,
  }) async {
    final res = await dio.post('/devices/', data: {
      "houseId": houseId,
      "roomId": roomId,
      "name": name,
    });
    return res.data['deviceId'];
  }

  Future<void> addEndpoint({
    required String deviceId,
    required int endpointId, // 0 hoặc 1
    required String name,
    required type,
  }) async {
    await dio.post('/devices/$deviceId/endpoints', data: {
      "id": endpointId,
      "name": name,
      "type": type,
    });
  }

  Future<void> sendCommand({
    required String deviceId,
    required int endpointId,
    required String command,
  }) async {
    await dio.post(
      '/devices/$deviceId/command',
      data: {
        "endpointId": endpointId,
        "command": command,
      },
    );
  }
  Future<void> deleteDevice(String deviceId) async {
    await dio.delete('/devices/$deviceId');
  }

  Future<void> deleteEndpoint({
    required String deviceId,
    required int endpointId,
  }) async {
    await dio.delete('/devices/$deviceId/endpoints/$endpointId');
  }
}
