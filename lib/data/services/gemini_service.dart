import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/logger.dart';
import '../models/message_model.dart';
import 'storage_service.dart';

final geminiServiceProvider = Provider<GeminiService>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return GeminiService(storage);
});

class GeminiService {
  GeminiService(this._storage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.geminiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: AppConstants.streamTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  final StorageService _storage;
  late final Dio _dio;

  Stream<String> streamMessage({
    required List<MessageModel> history,
    required String userMessage,
    required CancelToken cancelToken,
  }) async* {
    final apiKey = _storage.getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw const InvalidApiKeyException();
    }

    final contents = _buildContents(history, userMessage);

    final endpoint =
        '/models/${AppConstants.geminiModel}:streamGenerateContent?key=$apiKey&alt=sse';

    final body = {
      'contents': contents,
      'generationConfig': {
        'maxOutputTokens': AppConstants.maxTokens,
        'temperature': 0.7,
        'topP': 0.95,
      },
      'safetySettings': [
        {
          'category': 'HARM_CATEGORY_HARASSMENT',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
        },
        {
          'category': 'HARM_CATEGORY_HATE_SPEECH',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
        },
      ],
    };

    try {
      final response = await _dio.post<ResponseBody>(
        endpoint,
        data: body,
        cancelToken: cancelToken,
        options: Options(responseType: ResponseType.stream),
      );

      final stream = utf8.decoder.bind(response.data!.stream);
      final buffer = StringBuffer();

      await for (final chunk in stream) {
        if (cancelToken.isCancelled) break;

        buffer.write(chunk);

        final lines = buffer.toString().split('\n');
        buffer.clear();

        for (int i = 0; i < lines.length - 1; i++) {
          final line = lines[i].trim();
          if (line.startsWith('data: ')) {
            final jsonStr = line.substring(6).trim();
            if (jsonStr == '[DONE]' || jsonStr.isEmpty) continue;

            try {
              final json = jsonDecode(jsonStr) as Map<String, dynamic>;
              final text = _extractText(json);
              if (text != null && text.isNotEmpty) {
                yield text;
              }
            } catch (e) {
              AppLogger.w('Failed to parse SSE chunk: $e');
            }
          }
        }

        if (lines.isNotEmpty) {
          buffer.write(lines.last);
        }
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel ||
          cancelToken.isCancelled) {
        throw const StreamCancelledException();
      }
      _handleDioException(e);
    } catch (e) {
      if (e is AppException) rethrow;
      AppLogger.e('Gemini stream error', e);
      throw UnknownException(e.toString());
    }
  }

  Future<String> generateTitle(String firstUserMessage) async {
    final apiKey = _storage.getApiKey();
    if (apiKey == null || apiKey.isEmpty) return 'New Chat';

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/models/${AppConstants.geminiModel}:generateContent?key=$apiKey',
        data: {
          'contents': [
            {
              'role': 'user',
              'parts': [
                {
                  'text':
                      'Generate a short 4-6 word title for a conversation that starts with: "$firstUserMessage". Reply with only the title, no punctuation, no quotes.'
                }
              ]
            }
          ],
          'generationConfig': {'maxOutputTokens': 20, 'temperature': 0.3},
        },
      );

      final text = _extractText(response.data!);
      return text?.trim() ?? 'New Chat';
    } catch (e) {
      AppLogger.w('Title generation failed', e);
      return 'New Chat';
    }
  }

  List<Map<String, dynamic>> _buildContents(
    List<MessageModel> history,
    String userMessage,
  ) {
    final contents = <Map<String, dynamic>>[];

    for (final msg in history) {
      if (msg.role == MessageRole.system) continue;
      if (msg.content.isEmpty) continue;
      contents.add(msg.toGeminiPart());
    }

    contents.add({
      'role': 'user',
      'parts': [
        {'text': userMessage}
      ],
    });

    return contents;
  }

  String? _extractText(Map<String, dynamic> json) {
    try {
      final candidates = json['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) return null;
      final content = candidates[0]['content'] as Map<String, dynamic>?;
      if (content == null) return null;
      final parts = content['parts'] as List<dynamic>?;
      if (parts == null || parts.isEmpty) return null;
      return parts[0]['text'] as String?;
    } catch (e) {
      return null;
    }
  }

  Never _handleDioException(DioException e) {
    AppLogger.e('Dio error: ${e.type} - ${e.response?.statusCode}', e);
    switch (e.response?.statusCode) {
      case 401:
        throw const InvalidApiKeyException();
      case 429:
        throw const RateLimitException();
      case 500:
        throw ApiException('Server error. Try again later.', e.response?.statusCode);
      default:
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          throw const NetworkException('Connection timed out.');
        }
        throw NetworkException(
          e.message ?? 'Network error occurred.',
          e.response?.statusCode,
        );
    }
  }
}
