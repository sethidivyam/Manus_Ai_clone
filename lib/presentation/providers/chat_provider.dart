import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/logger.dart';
import '../../data/models/conversation_model.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/chat_repository.dart';

final currentConversationIdProvider = StateProvider<String?>((ref) => null);

final chatProvider =
    NotifierProviderFamily<ChatNotifier, ChatState, String>(ChatNotifier.new);

class ChatState {
  const ChatState({
    this.conversation,
    this.isStreaming = false,
    this.error,
  });

  final ConversationModel? conversation;
  final bool isStreaming;
  final String? error;

  List<MessageModel> get messages => conversation?.messages ?? [];

  ChatState copyWith({
    ConversationModel? conversation,
    bool? isStreaming,
    String? error,
    bool clearError = false,
  }) =>
      ChatState(
        conversation: conversation ?? this.conversation,
        isStreaming: isStreaming ?? this.isStreaming,
        error: clearError ? null : (error ?? this.error),
      );
}

class ChatNotifier extends FamilyNotifier<ChatState, String> {
  CancelToken? _cancelToken;
  StreamSubscription<String>? _streamSubscription;
  bool _stoppedByUser = false;

  @override
  ChatState build(String arg) {
    ref.onDispose(() {
      _cancelToken?.cancel('Widget disposed');
      _streamSubscription?.cancel();
    });

    final repo = ref.read(chatRepositoryProvider);
    final conversations = repo.getAllConversations();
    final existing = conversations.where((c) => c.id == arg).firstOrNull;

    if (existing != null) {
      return ChatState(conversation: existing);
    }

    final newConversation = ConversationModel(
      id: arg,
      title: 'New Chat',
      messages: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return ChatState(conversation: newConversation);
  }

  Future<void> sendMessage(String text, {bool skipUserMessage = false}) async {
    if (text.trim().isEmpty) return;
    if (state.isStreaming) return;

    final conversation = state.conversation ?? _createNewConversation();
    _cancelToken = CancelToken();
    _stoppedByUser = false;

    final userMessage =
        skipUserMessage ? null : MessageModel.user(content: text.trim());
    final assistantMessage = MessageModel.assistantStreaming();

    final updatedMessages = [
      ...conversation.messages,
      ?userMessage,
      assistantMessage,
    ];

    final updatedConversation = conversation.copyWith(
      messages: updatedMessages,
      updatedAt: DateTime.now(),
    );

    state = state.copyWith(
      conversation: updatedConversation,
      isStreaming: true,
      clearError: true,
    );

    final repo = ref.read(chatRepositoryProvider);
    final buffer = StringBuffer();

    try {
      final stream = repo.sendMessage(
        conversation: updatedConversation,
        userMessage: text.trim(),
        cancelToken: _cancelToken!,
      );

      await for (final token in stream) {
        if (_cancelToken?.isCancelled ?? false) break;

        buffer.write(token);

        final currentMessages = List<MessageModel>.from(
          state.conversation!.messages,
        );
        final lastIndex = currentMessages.length - 1;

        if (lastIndex >= 0 && currentMessages[lastIndex].isStreaming) {
          currentMessages[lastIndex] =
              currentMessages[lastIndex].copyWith(content: buffer.toString());
        }

        state = state.copyWith(
          conversation: state.conversation!.copyWith(
            messages: currentMessages,
          ),
        );
      }

      await _finalizeStream(buffer.toString(), conversation, text);
    } on StreamCancelledException {
      AppLogger.i('Stream cancelled by user');
      await _finalizeStream(buffer.toString(), conversation, text);
    } on AppException catch (e) {
      AppLogger.e('Chat error', e);
      _handleStreamError(e.message);
    } catch (e) {
      AppLogger.e('Unexpected chat error', e);
      _handleStreamError('An unexpected error occurred.');
    }
  }

  Future<void> _finalizeStream(
    String content,
    ConversationModel original,
    String userPrompt,
  ) async {
    final currentMessages = List<MessageModel>.from(
      state.conversation!.messages,
    );

    if (currentMessages.isNotEmpty && currentMessages.last.isStreaming) {
      currentMessages[currentMessages.length - 1] =
          currentMessages.last.copyWith(
        content: content.isEmpty ? 'No response generated.' : content,
        isStreaming: false,
        isStopped: _stoppedByUser && content.isNotEmpty,
      );
    }
    _stoppedByUser = false;

    final finalConversation = state.conversation!.copyWith(
      messages: currentMessages,
      updatedAt: DateTime.now(),
    );

    state = state.copyWith(
      conversation: finalConversation,
      isStreaming: false,
    );

    final repo = ref.read(chatRepositoryProvider);

    if (original.messages.isEmpty && finalConversation.title == 'New Chat') {
      final title = await repo.generateConversationTitle(userPrompt);
      final titled = finalConversation.copyWith(title: title);
      state = state.copyWith(conversation: titled);
      await repo.persistConversation(titled);
    } else {
      await repo.persistConversation(finalConversation);
    }

    ref.invalidate(conversationListProvider);
  }

  void _handleStreamError(String message) {
    final currentMessages = List<MessageModel>.from(
      state.conversation?.messages ?? [],
    );

    if (currentMessages.isNotEmpty && currentMessages.last.isStreaming) {
      currentMessages[currentMessages.length - 1] =
          currentMessages.last.copyWith(
        isStreaming: false,
        hasError: true,
        errorMessage: message,
      );
    }

    state = state.copyWith(
      conversation: state.conversation?.copyWith(messages: currentMessages),
      isStreaming: false,
      error: message,
    );
  }

  void stopStream() {
    _stoppedByUser = true;
    _cancelToken?.cancel('User stopped generation');
    _cancelToken = null;
  }

  Future<void> regenerate() async {
    if (state.isStreaming) return;
    final messages = state.conversation?.messages ?? [];
    final lastUserIdx =
        messages.lastIndexWhere((m) => m.role == MessageRole.user);
    if (lastUserIdx < 0) return;

    final lastUserText = messages[lastUserIdx].content;
    final trimmed = messages.sublist(0, lastUserIdx + 1);
    state = state.copyWith(
      conversation: state.conversation!.copyWith(messages: trimmed),
    );
    await sendMessage(lastUserText, skipUserMessage: true);
  }

  Future<void> editMessage(String messageId, String newContent) async {
    if (state.isStreaming) return;
    final messages = state.conversation?.messages ?? [];
    final idx = messages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return;

    final trimmed = messages.sublist(0, idx);
    state = state.copyWith(
      conversation: state.conversation!.copyWith(messages: trimmed),
    );
    await sendMessage(newContent);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  ConversationModel _createNewConversation() {
    return ConversationModel(
      id: arg,
      title: 'New Chat',
      messages: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}

// Conversation list provider

final conversationListProvider =
    NotifierProvider<ConversationListNotifier, List<ConversationModel>>(
  ConversationListNotifier.new,
);

class ConversationListNotifier
    extends Notifier<List<ConversationModel>> {
  @override
  List<ConversationModel> build() {
    return ref.read(chatRepositoryProvider).getAllConversations();
  }

  void refresh() {
    state = ref.read(chatRepositoryProvider).getAllConversations();
  }

  Future<void> deleteConversation(String id) async {
    await ref.read(chatRepositoryProvider).deleteConversation(id);
    state = state.where((c) => c.id != id).toList();
  }

  Future<void> renameConversation(String id, String newTitle) async {
    final idx = state.indexWhere((c) => c.id == id);
    if (idx < 0) return;
    final updated = state[idx].copyWith(title: newTitle);
    await ref.read(chatRepositoryProvider).persistConversation(updated);
    final newState = List<ConversationModel>.from(state);
    newState[idx] = updated;
    state = newState;
  }
}

final conversationSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredConversationsProvider = Provider<List<ConversationModel>>((ref) {
  final conversations = ref.watch(conversationListProvider);
  final query = ref.watch(conversationSearchQueryProvider).trim().toLowerCase();

  if (query.isEmpty) return conversations;

  return conversations.where((c) {
    return c.title.toLowerCase().contains(query) ||
        c.messages.any((m) => m.content.toLowerCase().contains(query));
  }).toList();
});
