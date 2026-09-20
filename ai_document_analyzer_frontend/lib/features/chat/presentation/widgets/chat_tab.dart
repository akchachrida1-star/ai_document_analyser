import 'package:ai_document_analyzer/core/theme/theme.dart';
import 'package:ai_document_analyzer/features/chat/data/models/chat_message.dart';
import 'package:ai_document_analyzer/features/chat/providers/chat_providers.dart';
import 'package:ai_document_analyzer/features/documents/presentation/widgets/async_section_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The Chat tab on the results page: a message thread scoped to one
/// document, with its own scrolling list and a fixed input bar. Unlike
/// the other tabs, this does NOT go inside a SingleChildScrollView —
/// it manages its own scrolling internally.
class ChatTab extends ConsumerStatefulWidget {
  const ChatTab({super.key, required this.documentId});

  final int documentId;

  @override
  ConsumerState<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends ConsumerState<ChatTab> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _send() {
    final text = _inputController.text;
    if (text.trim().isEmpty) return;
    ref.read(chatControllerProvider(widget.documentId).notifier).send(text);
    _inputController.clear();
    _scrollToBottom();
  }

  /// Version-agnostic replacement for `.valueOrNull?.length` — works on
  /// any riverpod version that supports `.maybeWhen` (all of them).
  int _messageCount(AsyncValue<List<ChatMessage>>? value) {
    if (value == null) return 0;
    return value.maybeWhen(data: (data) => data.length, orElse: () => 0);
  }

  @override
  Widget build(BuildContext context) {
    final provider = chatControllerProvider(widget.documentId);
    final state = ref.watch(provider);

    ref.listen(provider, (previous, next) {
      if (next.sendError != null && next.sendError != previous?.sendError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.sendError!),
            backgroundColor: AppColors.danger,
          ),
        );
      }
      final prevCount = _messageCount(previous?.messages);
      final nextCount = _messageCount(next.messages);
      if (nextCount > prevCount) {
        _scrollToBottom();
      }
    });

    return Column(
      children: [
        Expanded(
          child: AsyncSectionView<List<ChatMessage>>(
            value: state.messages,
            loadingLabel: 'Loading conversation…',
            onRetry: () => ref.read(provider.notifier).refresh(),
            builder: (context, messages) {
              if (messages.isEmpty) {
                return const _ChatEmptyState();
              }
              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: messages.length,
                itemBuilder: (context, index) =>
                    _ChatBubble(message: messages[index]),
              );
            },
          ),
        ),
        if (state.sending) const _TypingIndicator(),
        _ChatInputBar(
          controller: _inputController,
          enabled: !state.sending,
          onSend: _send,
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final hasError = message.isError;

    final bubbleColor = isUser
        ? AppColors.primary
        : (hasError ? AppColors.dangerSurface : AppColors.white);
    final textColor = isUser
        ? AppColors.white
        : (hasError ? AppColors.danger : AppColors.slate900);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isUser ? 14 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 14),
          ),
          border: isUser
              ? null
              : Border.all(
            color: hasError
                ? AppColors.danger.withOpacity(0.3)
                : AppColors.slate200,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        size: 14, color: AppColors.danger),
                    const SizedBox(width: 4),
                    Text(
                      "Couldn't generate a response",
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              message.content,
              style: AppTextStyles.body.copyWith(color: textColor, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Text('Thinking…', style: AppTextStyles.bodySm),
          ],
        ),
      ),
    );
  }
}

class _ChatEmptyState extends StatelessWidget {
  const _ChatEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.chat_bubble_outline_rounded,
                size: 40, color: AppColors.slate300),
            const SizedBox(height: 12),
            Text(
              'Ask a question about this document to get started.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatInputBar extends StatelessWidget {
  const _ChatInputBar({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.slate200)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: enabled,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) {
                  if (enabled) onSend();
                },
                decoration: InputDecoration(
                  hintText: 'Ask about this document...',
                  filled: true,
                  fillColor: AppColors.slate50,
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.slate200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.slate200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.6),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _SendButton(enabled: enabled, onTap: onSend),
          ],
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? AppColors.primary : AppColors.slate300,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: enabled ? onTap : null,
        customBorder: const CircleBorder(),
        child: const Padding(
          padding: EdgeInsets.all(12),
          child: Icon(Icons.arrow_upward_rounded, color: AppColors.white, size: 20),
        ),
      ),
    );
  }
}