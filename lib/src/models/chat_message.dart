class ChatMessage {
  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.role,
    required this.content,
    required this.createdAt,
    required this.isStarred,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String role;
  final String content;
  final int createdAt;
  final bool isStarred;

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? role,
    String? content,
    int? createdAt,
    bool? isStarred,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      role: role ?? this.role,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isStarred: isStarred ?? this.isStarred,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'role': role,
      'content': content,
      'created_at': createdAt,
      'is_starred': isStarred ? 1 : 0,
    };
  }

  static ChatMessage fromMap(Map<String, Object?> map) {
    return ChatMessage(
      id: map['id'] as String,
      conversationId: map['conversation_id'] as String,
      senderId: map['sender_id'] as String,
      role: map['role'] as String,
      content: map['content'] as String,
      createdAt: map['created_at'] as int,
      isStarred: (map['is_starred'] as int) == 1,
    );
  }
}
