class GroupMember {
  final int? id;
  final int groupId;
  final int userId;
  final DateTime addedAt;

  GroupMember({
    this.id,
    required this.groupId,
    required this.userId,
    required this.addedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'userId': userId,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory GroupMember.fromMap(Map<String, dynamic> map) {
    return GroupMember(
      id: map['id'],
      groupId: map['groupId'],
      userId: map['userId'],
      addedAt: DateTime.parse(map['addedAt']),
    );
  }
}
