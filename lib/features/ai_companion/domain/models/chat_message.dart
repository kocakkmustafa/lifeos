import 'package:uuid/uuid.dart';

enum ChatMessageRole { user, assistant }

class ChatMessage {
  final String id;
  final String content;
  final ChatMessageRole role;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.role,
    required this.timestamp,
  });

  ChatMessage.user({
    required String content,
    String? id,
    DateTime? timestamp,
  })  : id = id ?? const Uuid().v4(),
        content = content,
        role = ChatMessageRole.user,
        timestamp = timestamp ?? DateTime.now();

  ChatMessage.assistant({
    required String content,
    String? id,
    DateTime? timestamp,
  })  : id = id ?? const Uuid().v4(),
        content = content,
        role = ChatMessageRole.assistant,
        timestamp = timestamp ?? DateTime.now();

  /// Convert to JSON-compatible map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'role': role.name,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create from JSON-compatible map (for storage)
  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String? ?? const Uuid().v4(),
      content: map['content'] as String? ?? '',
      role: (map['role'] as String?) == 'assistant'
          ? ChatMessageRole.assistant
          : ChatMessageRole.user,
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'] as String)
          : DateTime.now(),
    );
  }

  ChatMessage copyWith({
    String? id,
    String? content,
    ChatMessageRole? role,
    DateTime? timestamp,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      role: role ?? this.role,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatMessage &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          content == other.content &&
          role == other.role &&
          timestamp == other.timestamp;

  @override
  int get hashCode =>
      id.hashCode ^ content.hashCode ^ role.hashCode ^ timestamp.hashCode;
}
