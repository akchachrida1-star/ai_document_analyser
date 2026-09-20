import 'package:ai_document_analyzer/features/chat/data/models/chat_message.dart';

/// A chat thread scoped to one document — mirrors backend schemas.chat.ChatSessionOut.
class ChatSession {
  final int id;
  final int documentId;
  final int userId;
  final String? title;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChatSession({
    required this.id,
    required this.documentId,
    required this.userId,
    this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'] as int,
      documentId: json['document_id'] as int,
      userId: json['user_id'] as int,
      title: json['title'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

/// Mirrors schemas.chat.ChatSessionWithMessages — returned by
/// GET /chat/sessions/{session_id}.
class ChatSessionWithMessages extends ChatSession {
  final List<ChatMessage> messages;

  const ChatSessionWithMessages({
    required super.id,
    required super.documentId,
    required super.userId,
    super.title,
    required super.createdAt,
    required super.updatedAt,
    required this.messages,
  });

  factory ChatSessionWithMessages.fromJson(Map<String, dynamic> json) {
    final messagesJson = (json['messages'] as List<dynamic>? ?? []);
    return ChatSessionWithMessages(
      id: json['id'] as int,
      documentId: json['document_id'] as int,
      userId: json['user_id'] as int,
      title: json['title'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      messages: messagesJson
          .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}