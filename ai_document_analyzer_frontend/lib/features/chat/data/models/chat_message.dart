/// A single turn in a chat session — mirrors backend schemas.chat.ChatMessageOut.
class ChatMessage {
  final int id;
  final String role; // "user" | "assistant"
  final String content;
  final String? model;
  final int? promptTokens;
  final int? completionTokens;
  final String? errorMessage;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.model,
    this.promptTokens,
    this.completionTokens,
    this.errorMessage,
    required this.createdAt,
  });

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';

  /// True if the assistant message represents a failed generation
  /// (backend still persists these so the thread isn't missing a reply).
  bool get isError => errorMessage != null;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as int,
      role: json['role'] as String,
      content: json['content'] as String,
      model: json['model'] as String?,
      promptTokens: json['prompt_tokens'] as int?,
      completionTokens: json['completion_tokens'] as int?,
      errorMessage: json['error_message'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role,
      'content': content,
      'model': model,
      'prompt_tokens': promptTokens,
      'completion_tokens': completionTokens,
      'error_message': errorMessage,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// Returned by POST /chat/sessions/{session_id}/messages — the user's
/// message plus the assistant's reply, in one round trip.
class ChatAskResponse {
  final ChatMessage userMessage;
  final ChatMessage assistantMessage;

  const ChatAskResponse({
    required this.userMessage,
    required this.assistantMessage,
  });

  factory ChatAskResponse.fromJson(Map<String, dynamic> json) {
    return ChatAskResponse(
      userMessage: ChatMessage.fromJson(json['user_message'] as Map<String, dynamic>),
      assistantMessage: ChatMessage.fromJson(json['assistant_message'] as Map<String, dynamic>),
    );
  }
}