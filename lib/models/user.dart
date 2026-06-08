class User {
  final int? id;
  final String username;
  final String password;
  final String email;
  final bool isAdmin;
  final DateTime createdAt;

  User({
    this.id,
    required this.username,
    required this.password,
    required this.email,
    required this.isAdmin,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'email': email,
      'isAdmin': isAdmin ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      email: map['email'],
      isAdmin: map['isAdmin'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
