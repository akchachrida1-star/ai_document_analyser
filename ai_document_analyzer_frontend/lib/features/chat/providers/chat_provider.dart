import 'package:ai_document_analyzer/core/providers/api_client_provider.dart';
import 'package:ai_document_analyzer/features/chat/data/repository/chat_repository.dart';
import 'package:ai_document_analyzer/features/chat/data/services/chat_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService(ref.watch(apiClientProvider));
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(chatServiceProvider));
});

/// Sessions for a given document. Family so each document's chat list is
/// cached/fetched independently. Call `ref.invalidate(chatSessionsProvider(documentId))`
/// after creating/deleting a session to refresh the list.
final chatSessionsProvider = FutureProvider.family((ref, int documentId) {
  return ref.watch(chatRepositoryProvider).listSessions(documentId);
});

/// A single session with its full message history. Family so each open
/// chat screen watches only its own session. Call
/// `ref.invalidate(chatSessionProvider(sessionId))` after sending a message
/// to refresh from the server, or update local state optimistically in the
/// UI layer instead if you want the reply to appear without a refetch.
final chatSessionProvider = FutureProvider.family((ref, int sessionId) {
  return ref.watch(chatRepositoryProvider).getSession(sessionId);
});