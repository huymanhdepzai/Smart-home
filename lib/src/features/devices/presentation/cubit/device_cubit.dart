// lib/features/devices/presentation/bloc/device_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../data/models/device_model.dart';
import '../../data/repositories/device_repository.dart';

part 'device_cubit.freezed.dart';

@freezed
class DeviceState with _$DeviceState {
  const factory DeviceState.initial() = _Initial;
  const factory DeviceState.loading() = _Loading;
  const factory DeviceState.loaded(List<DeviceModel> devices) = _Loaded;
  // Trạng thái dùng cho kiểm tra phòng
  const factory DeviceState.roomChecked({required bool hasDevice, DeviceModel? device}) = _RoomChecked;
  // Trạng thái đăng ký thiết bị thành công
  const factory DeviceState.registrationSuccess(String deviceId) = _RegistrationSuccess;
  const factory DeviceState.failure(String message) = _Failure;
}

class DeviceCubit extends Cubit<DeviceState> {
  final DeviceRepository repo;
  DeviceCubit(this.repo) : super(const DeviceState.initial());

  // 1. Kiểm tra thiết bị trong phòng
  Future<void> checkDeviceInRoom(String roomId) async {
    emit(const DeviceState.loading());
    try {
      final devices = await repo.getDevicesByRoom(roomId);
      if (devices.isEmpty) {
        emit(const DeviceState.roomChecked(hasDevice: false));
      } else {
        emit(DeviceState.roomChecked(hasDevice: true, device: devices.first));
      }
    } catch (e) {
      emit(DeviceState.failure('Kiểm tra phòng thất bại: $e'));
    }
  }

  // 2. Đăng ký thiết bị mới (gọi sau khi ESP32 config thành công)
  Future<void> registerDevice({
    required String houseId,
    required String roomId,
    required String name,
  }) async {
    emit(const DeviceState.loading());
    try {
      final deviceId = await repo.createDevice(houseId: houseId, roomId: roomId, name: name);
      emit(DeviceState.registrationSuccess(deviceId));
    } catch (e) {
      emit(DeviceState.failure('Lưu thiết bị thất bại: $e'));
    }
  }
}