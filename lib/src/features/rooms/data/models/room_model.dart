class RoomModel {
  final String id;
  final String houseId;
  final String name;
  final int floor;
  final DateTime? createdAt;

  RoomModel({
    required this.id,
    required this.houseId,
    required this.name,
    required this.floor,
    this.createdAt,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: (json['_id'] ?? '').toString(),
      houseId: (json['houseId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      floor: (json['floor'] is int) ? json['floor'] as int : int.tryParse('${json['floor']}') ?? 0,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
    );
  }
}
