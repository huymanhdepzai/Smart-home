import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_model.freezed.dart';
part 'device_model.g.dart';

@freezed
class DeviceModel with _$DeviceModel {
  const factory DeviceModel({
    @JsonKey(name: '_id') required String id,
    required String houseId,
    required String roomId,
    required String name,
    String? serialNo,
    String? bleMac,
    bool? isOnline,
    DateTime? lastSeenAt,
    DateTime? createdAt,
    List<DeviceEndpointModel>? endpoints,
  }) = _DeviceModel;

  factory DeviceModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceModelFromJson(json);
}

/// ----------------- Endpoint -----------------

@freezed
class DeviceEndpointModel with _$DeviceEndpointModel {
  const factory DeviceEndpointModel({
    required int id,
    required String name,
    required String type,

    /// value có thể là int hoặc object {temperature, humidity}
    @DeviceEndpointValueConverter() required DeviceEndpointValue value,

    @JsonKey(name: 'lastUpdated') DateTime? lastUpdated,
  }) = _DeviceEndpointModel;

  factory DeviceEndpointModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceEndpointModelFromJson(json);
}

/// ----------------- Value Union -----------------

@freezed
sealed class DeviceEndpointValue with _$DeviceEndpointValue {
  const factory DeviceEndpointValue.switchValue(int v) = SwitchValue;

  const factory DeviceEndpointValue.dht11Value({
    required double temperature,
    required double humidity,
  }) = Dht11Value;
}

/// ----------------- Converter -----------------

class DeviceEndpointValueConverter
    implements JsonConverter<DeviceEndpointValue, Object?> {
  const DeviceEndpointValueConverter();

  @override
  DeviceEndpointValue fromJson(Object? json) {
    // value: 0/1
    if (json is int) return DeviceEndpointValue.switchValue(json);
    if (json is num) return DeviceEndpointValue.switchValue(json.toInt());

    // value: {temperature: 22.2, humidity: 57.0}
    if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      final t = (map['temperature'] as num?)?.toDouble();
      final h = (map['humidity'] as num?)?.toDouble();
      if (t != null && h != null) {
        return DeviceEndpointValue.dht11Value(temperature: t, humidity: h);
      }
    }

    // fallback an toàn
    return const DeviceEndpointValue.switchValue(0);
  }

  @override
  Object? toJson(DeviceEndpointValue object) {
    return object.when(
      switchValue: (v) => v,
      dht11Value: (temperature, humidity) => {
        'temperature': temperature,
        'humidity': humidity,
      },
    );
  }
}
