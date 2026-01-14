import 'package:dio/dio.dart';
import '../models/house_model.dart';

class HouseRemoteDataSource {
  final Dio dio;
  HouseRemoteDataSource(this.dio);

  Future<List<HouseModel>> getHouses() async {
    final res = await dio.get('/houses/');
    final data = res.data as List<dynamic>;
    return data.map((e) => HouseModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<HouseModel> createHouse({
    required String name,
    required String address,
    required String mapId,
  }) async {
    final res = await dio.post(
      '/houses/',
      data: {
        "name": name,
        "address": address,
        "mapId": mapId,
      },
    );

    final data = res.data as Map<String, dynamic>;
    final houseId = data["houseId"] as String;
    // final ownerId = data["ownerId"] as String;


    final fakeJson = <String, dynamic>{
      "_id": houseId,
      // "ownerId": ownerId,
      "name": name,
      "address": address,
      "mapId": mapId,
    };

    return HouseModel.fromJson(fakeJson);
  }
  Future<void> deleteHouse(String houseId) async {
    await dio.delete('/houses/$houseId');
  }
}
