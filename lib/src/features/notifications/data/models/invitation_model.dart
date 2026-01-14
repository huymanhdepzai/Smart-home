class InvitationModel {
  final String id;
  final String houseId;
  final String userId;
  final String role;
  final String status;
  final String invitedBy;
  final String joinedAt;
  final String houseName;
  final String ownerName;

  InvitationModel({
    required this.id,
    required this.houseId,
    required this.userId,
    required this.role,
    required this.status,
    required this.invitedBy,
    required this.joinedAt,
    required this.houseName,
    required this.ownerName,
  });

  factory InvitationModel.fromJson(Map<String, dynamic> json) {
    return InvitationModel(
      id: (json['_id'] ?? '').toString(),
      houseId: (json['houseId'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      invitedBy: (json['invitedBy'] ?? '').toString(),
      joinedAt: (json['joinedAt'] ?? '').toString(),
      houseName: (json['houseName'] ?? '').toString(),
      ownerName: (json['ownerName'] ?? '').toString(),
    );
  }
}
