import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/logger.dart';
import '../models/conversation_model.dart';
import '../services/gemini_service.dart';
import '../services/storage_service.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(
    ref.watch(geminiServiceProvider),
    ref.watch(storageServiceProvider),
  );
});

class ChatRepository {
  ChatRepository(this._geminiService, this._storage);

  final GeminiService _geminiService;
  final StorageService _storage;

  Stream<String> sendMessage({
    required ConversationModel conversation,
    required String userMessage,
    required CancelToken cancelToken,
  }) {
    return _geminiService.streamMessage(
      history: conversation.messages
          .where((m) => !m.isStreaming && !m.hasError)
          .toList(),
      userMessage: userMessage,
      cancelToken: cancelToken,
    );
  }

  Future<String> generateConversationTitle(String firstMessage) async {
    try {
      return await _geminiService.generateTitle(firstMessage);
    } catch (e) {
      AppLogger.w('Could not generate title', e);
      if (firstMessage.length > 40) {
        return '${firstMessage.substring(0, 37)}...';
      }
      return firstMessage;
    }
  }

  Future<void> persistConversation(ConversationModel conversation) async {
    try {
      await _storage.saveConversation(conversation);
    } catch (e) {
      AppLogger.e('Failed to persist conversation', e);
      if (e is AppException) rethrow;
      throw StorageException('Failed to save conversation');
    }
  }

  Future<void> deleteConversation(String id) async {
    await _storage.deleteConversation(id);
  }

  List<ConversationModel> getAllConversations() {
    return _storage.getConversations();
  }
}
