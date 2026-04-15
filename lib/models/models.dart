import 'package:uuid/uuid.dart';

enum MessageRole { user, assistant }

enum MessageStatus { sending, sent, error }

class ChatMessage {
  final String id;
  final String content;
  final String? imagePath; 
  final MessageRole role;
  final DateTime timestamp;
  MessageStatus status;

  ChatMessage({
    String? id,
    required this.content,
    this.imagePath,
    required this.role,
    DateTime? timestamp,
    this.status = MessageStatus.sent,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap(String sessionId) => {
        'id': id,
        'sessionId': sessionId,
        'content': content,
        'imagePath': imagePath,
        'role': role.name,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
      };

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
        id: map['id'],
        content: map['content'],
        imagePath: map['imagePath'],
        role: MessageRole.values.firstWhere((r) => r.name == map['role']),
        timestamp: DateTime.parse(map['timestamp']),
        status: MessageStatus.values.firstWhere((s) => s.name == map['status']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'imagePath': imagePath,
        'role': role.name,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'],
        content: json['content'],
        imagePath: json['imagePath'],
        role: MessageRole.values.firstWhere((r) => r.name == json['role']),
        timestamp: DateTime.parse(json['timestamp']),
        status: MessageStatus.values.firstWhere((s) => s.name == json['status']),
      );
}

class ChatSession {
  final String id;
  String title;
  String? metadata; // Stores the current topic (e.g., 'project', 'story')
  final List<ChatMessage> messages;
  final DateTime createdAt;
  DateTime updatedAt;

  ChatSession({
    String? id,
    required this.title,
    this.metadata,
    List<ChatMessage>? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        messages = messages ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'metadata': metadata,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ChatSession.fromMap(Map<String, dynamic> map, List<ChatMessage> messages) =>
      ChatSession(
        id: map['id'],
        title: map['title'],
        metadata: map['metadata'],
        messages: messages,
        createdAt: DateTime.parse(map['createdAt']),
        updatedAt: DateTime.parse(map['updatedAt']),
      );
}

class User {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
  });
}
