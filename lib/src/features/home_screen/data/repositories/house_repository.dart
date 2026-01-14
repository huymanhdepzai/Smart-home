import '../datasources/house_remote_datasource.dart';
import '../models/house_model.dart';

class HouseRepository {
  final HouseRemoteDataSource remote;
  HouseRepository(this.remote);

  Future<List<HouseModel>> getHouses() => remote.getHouses();
  Future<HouseModel> createHouse({
    required String name,
    required String address,
    required String mapId,
  }) =>
      remote.createHouse(name: name, address: address, mapId: mapId);
  Future<void> deleteHouse(String houseId) => remote.deleteHouse(houseId);

}
