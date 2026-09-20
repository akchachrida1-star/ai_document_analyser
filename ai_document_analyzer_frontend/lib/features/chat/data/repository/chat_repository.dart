import 'package:ai_document_analyzer/features/chat/data/models/chat_message.dart';
import 'package:ai_document_analyzer/features/chat/data/models/chat_session.dart';
import 'package:ai_document_analyzer/features/chat/data/services/chat_service.dart';

/// Domain-facing chat operations for a document. Chat is a single backend
/// router today, so this mostly passes through to ChatService — kept as
/// its own repository (rather than folding into DocumentRepository) since
/// chat sessions/messages are their own entities with their own lifecycle,
/// not a property of the document itself.
class ChatRepository {
  final ChatService _chatService;

  ChatRepository(this._chatService);

  // ---------- Sessions ----------

  Future<ChatSession> createSession(int documentId, {String? title}) {
    return _chatService.createSession(documentId, title: title);
  }

  Future<List<ChatSession>> listSessions(int documentId) {
    return _chatService.listSessions(documentId);
  }

  Future<ChatSessionWithMessages> getSession(int sessionId) {
    return _chatService.getSession(sessionId);
  }

  Future<ChatSession> renameSession(int sessionId, String title) {
    return _chatService.renameSession(sessionId, title);
  }

  Future<void> deleteSession(int sessionId) {
    return _chatService.deleteSession(sessionId);
  }

  // ---------- Messages ----------

  Future<ChatAskResponse> sendMessage(int sessionId, String content) {
    return _chatService.sendMessage(sessionId, content);
  }

  /// Convenience: creates a fresh session for a document and immediately
  /// asks the first question, for a "new chat" entry point in the UI.
  Future<({ChatSession session, ChatAskResponse firstExchange})> startChat({
    required int documentId,
    required String firstMessage,
    String? title,
  }) async {
    final session = await createSession(documentId, title: title);
    final firstExchange = await sendMessage(session.id, firstMessage);
    return (session: session, firstExchange: firstExchange);
  }
}