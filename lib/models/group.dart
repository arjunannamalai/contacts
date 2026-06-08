class Group {
  final int? id;
  final String name;
  final String description;
  final int adminId;
  final DateTime createdAt;

  Group({
    this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'adminId': adminId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Group.fromMap(Map<String, dynamic> map) {
    return Group(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      adminId: map['adminId'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
