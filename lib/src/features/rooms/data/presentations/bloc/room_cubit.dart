import 'package:flutter_bloc/flutter_bloc.dart';
import '../../datasources/room_remote_datasource.dart';
import '../../models/room_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';



sealed class RoomsState {}

class RoomsInitial extends RoomsState {}

class RoomsLoading extends RoomsState {}

class RoomsLoaded extends RoomsState {
  final List<RoomModel> rooms;
  RoomsLoaded(this.rooms);
}

class RoomsFailure extends RoomsState {
  final String message;
  RoomsFailure(this.message);
}

class RoomsCubit extends Cubit<RoomsState> {
  final RoomsRemoteDataSource remote;
  RoomsCubit(this.remote) : super(RoomsInitial());

  Future<void> fetch(String houseId) async {
    emit(RoomsLoading());
    try {
      final rooms = await remote.getRoomsByHouseId(houseId);
      emit(RoomsLoaded(rooms));
    } catch (e) {
      emit(RoomsFailure(e.toString()));
    }
  }
  // RoomsCubit.dart
  Future<String?> createRoom({
    required String houseId,
    required String name,
    required int floor,
  }) async {
    try {
      // TODO: gọi repo / datasource
      await remote.createRoom(
        houseId: houseId,
        name: name,
        floor: floor,
      );

      // Sau khi tạo xong có thể fetch lại luôn (tuỳ bạn):
      final rooms = await remote.getRoomsByHouseId(houseId);
      emit(RoomsLoaded(rooms));

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateRoom({
    required String houseId,
    required String roomId,
    required String name,
    required int floor,
  }) async {
    try {
      await remote.updateRoom(
        roomId: roomId,
        name: name,
        floor: floor,
      );

      final rooms = await remote.getRoomsByHouseId(houseId);
      emit(RoomsLoaded(rooms));

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteRoom({
    required String houseId,
    required String roomId,
  }) async {
    try {
      await remote.deleteRoom(roomId: roomId);

      final rooms = await remote.getRoomsByHouseId(houseId);
      emit(RoomsLoaded(rooms));

      return null;
    } catch (e) {
      return e.toString();
    }
  }



}
