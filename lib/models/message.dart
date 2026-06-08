class Message {
  final int? id;
  final int groupId;
  final int senderId;
  final String content;
  final DateTime sentAt;

  Message({
    this.id,
    required this.groupId,
    required this.senderId,
    required this.content,
    required this.sentAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'senderId': senderId,
      'content': content,
      'sentAt': sentAt.toIso8601String(),
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'],
      groupId: map['groupId'],
      senderId: map['senderId'],
      content: map['content'],
      sentAt: DateTime.parse(map['sentAt']),
    );
  }
}
