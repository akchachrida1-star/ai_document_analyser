import 'package:ai_document_analyzer/core/network/api_exception.dart';
import 'package:ai_document_analyzer/core/providers/api_client_provider.dart';
import 'package:ai_document_analyzer/features/chat/data/models/chat_message.dart';
import 'package:ai_document_analyzer/features/chat/data/repository/chat_repository.dart';
import 'package:ai_document_analyzer/features/chat/data/services/chat_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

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

// ============================================================
// Live chat controller — drives a single chat screen for one document.
// Mirrors ResultsController's shape: StateNotifier + family provider.
// ============================================================

class ChatState {
  /// Message thread for the active session. Loading while the initial
  /// session lookup / history fetch is in flight.
  final AsyncValue<List<ChatMessage>> messages;

  /// Null until a session exists — created lazily on first send.
  final int? sessionId;

  /// True while waiting for a reply after send() (drives the typing
  /// indicator and disables the input).
  final bool sending;

  /// Set when the last send() failed; cleared on the next attempt.
  final String? sendError;

  const ChatState({
    this.messages = const AsyncValue.loading(),
    this.sessionId,
    this.sending = false,
    this.sendError,
  });

  ChatState copyWith({
    AsyncValue<List<ChatMessage>>? messages,
    int? sessionId,
    bool? sending,
    String? sendError,
    bool clearSendError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      sessionId: sessionId ?? this.sessionId,
      sending: sending ?? this.sending,
      sendError: clearSendError ? null : (sendError ?? this.sendError),
    );
  }
}

class ChatController extends StateNotifier<ChatState> {
  final ChatRepository _repository;
  final int documentId;

  ChatController(this._repository, this.documentId) : super(const ChatState()) {
    _loadExistingSession();
  }

  Future<void> _loadExistingSession() async {
    state = state.copyWith(messages: const AsyncValue.loading());
    try {
      // Sessions come back most-recently-updated first (backend orders
      // by updated_at desc) — pick that one up rather than starting fresh
      // every time the tab is opened.
      final sessions = await _repository.listSessions(documentId);
      if (sessions.isEmpty) {
        state = state.copyWith(messages: const AsyncValue.data([]));
        return;
      }
      final latest = sessions.first;
      final withMessages = await _repository.getSession(latest.id);
      state = state.copyWith(
        messages: AsyncValue.data(withMessages.messages),
        sessionId: withMessages.id,
      );
    } catch (e, st) {
      state = state.copyWith(messages: AsyncValue.error(e, st));
    }
  }

  Future<void> refresh() => _loadExistingSession();

  Future<void> send(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || state.sending) return;

    final currentMessages = state.messages.maybeWhen(
      data: (data) => data,
      orElse: () => const <ChatMessage>[],
    );

    // Optimistic bubble so the user's message appears instantly, before
    // the (potentially slow, local-LLM) reply comes back.
    final optimisticUserMessage = ChatMessage(
      id: -DateTime.now().millisecondsSinceEpoch,
      role: 'user',
      content: trimmed,
      createdAt: DateTime.now(),
    );

    state = state.copyWith(
      messages: AsyncValue.data([...currentMessages, optimisticUserMessage]),
      sending: true,
      clearSendError: true,
    );

    try {
      final sessionId =
          state.sessionId ?? (await _repository.createSession(documentId)).id;
      final response = await _repository.sendMessage(sessionId, trimmed);

      state = state.copyWith(
        messages: AsyncValue.data([
          ...currentMessages,
          response.userMessage,
          response.assistantMessage,
        ]),
        sessionId: sessionId,
        sending: false,
      );
    } catch (e) {
      // Drop the optimistic bubble — the real user message (if it made it
      // to the server before the failure) will reappear on next refresh.
      state = state.copyWith(
        messages: AsyncValue.data(currentMessages),
        sending: false,
        sendError: e is ApiException ? e.message : e.toString(),
      );
    }
  }
}

final chatControllerProvider =
StateNotifierProvider.family<ChatController, ChatState, int>((ref, documentId) {
  return ChatController(ref.watch(chatRepositoryProvider), documentId);
});