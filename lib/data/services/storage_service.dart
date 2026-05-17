import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/logger.dart';
import '../models/conversation_model.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

class StorageService {
  Box<ConversationModel> get _conversationsBox =>
      Hive.box<ConversationModel>(AppConstants.conversationsBoxName);

  Box<dynamic> get _settingsBox =>
      Hive.box(AppConstants.settingsBoxName);

  Box<dynamic> get _dynamicBox => Hive.box(AppConstants.settingsBoxName);

  // Conversations

  List<ConversationModel> getConversations() {
    try {
      final list = _conversationsBox.values.toList();
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    } catch (e) {
      AppLogger.e('Failed to get conversations', e);
      throw StorageException('Failed to load conversations');
    }
  }

  ConversationModel? getConversation(String id) {
    try {
      return _conversationsBox.get(id);
    } catch (e) {
      AppLogger.e('Failed to get conversation: $id', e);
      return null;
    }
  }

  Future<void> saveConversation(ConversationModel conversation) async {
    try {
      await _conversationsBox.put(conversation.id, conversation);
    } catch (e) {
      AppLogger.e('Failed to save conversation', e);
      throw StorageException('Failed to save conversation');
    }
  }

  Future<void> deleteConversation(String id) async {
    try {
      await _conversationsBox.delete(id);
    } catch (e) {
      AppLogger.e('Failed to delete conversation: $id', e);
      throw StorageException('Failed to delete conversation');
    }
  }

  Future<void> clearAllConversations() async {
    try {
      await _conversationsBox.clear();
    } catch (e) {
      AppLogger.e('Failed to clear conversations', e);
      throw StorageException('Failed to clear conversations');
    }
  }

  // Settings

  bool isOnboardingComplete() {
    return (_settingsBox.get(AppConstants.onboardingKey, defaultValue: false) as bool?) ?? false;
  }

  Future<void> setOnboardingComplete() async {
    await _settingsBox.put(AppConstants.onboardingKey, true);
  }

  ThemeMode getThemeMode() {
    final raw = _dynamicBox.get(AppConstants.themeKey, defaultValue: 2) as int; // 2 = dark
    return ThemeMode.values[raw.clamp(0, ThemeMode.values.length - 1)];
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _dynamicBox.put(AppConstants.themeKey, mode.index);
  }

  String? getApiKey() {
    return _dynamicBox.get(AppConstants.apiKeyHiveKey) as String?;
  }

  Future<void> saveApiKey(String key) async {
    await _dynamicBox.put(AppConstants.apiKeyHiveKey, key);
  }

  Future<void> clearOnboarding() async {
    await _settingsBox.delete(AppConstants.onboardingKey);
  }
}
