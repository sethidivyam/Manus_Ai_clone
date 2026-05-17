import 'package:hive/hive.dart';

part 'message_model.g.dart';

@HiveType(typeId: 1)
enum MessageRole {
  @HiveField(0)
  user,
  @HiveField(1)
  assistant,
  @HiveField(2)
  system,
}

@HiveType(typeId: 0)
class MessageModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final MessageRole role;

  @HiveField(2)
  String content;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  bool isStreaming;

  @HiveField(5)
  bool hasError;

  @HiveField(6)
  String? errorMessage;

  @HiveField(7)
  bool isStopped;

  MessageModel({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.isStreaming = false,
    this.hasError = false,
    this.errorMessage,
    this.isStopped = false,
  });

  factory MessageModel.user({required String content}) => MessageModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        role: MessageRole.user,
        content: content,
        createdAt: DateTime.now(),
      );

  factory MessageModel.assistantStreaming() => MessageModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        role: MessageRole.assistant,
        content: '',
        createdAt: DateTime.now(),
        isStreaming: true,
      );

  MessageModel copyWith({
    String? content,
    bool? isStreaming,
    bool? hasError,
    String? errorMessage,
    bool? isStopped,
  }) =>
      MessageModel(
        id: id,
        role: role,
        content: content ?? this.content,
        createdAt: createdAt,
        isStreaming: isStreaming ?? this.isStreaming,
        hasError: hasError ?? this.hasError,
        errorMessage: errorMessage ?? this.errorMessage,
        isStopped: isStopped ?? this.isStopped,
      );

  Map<String, dynamic> toGeminiPart() => {
        'role': role == MessageRole.user ? 'user' : 'model',
        'parts': [
          {'text': content}
        ],
      };
}
