import 'package:hive/hive.dart';
import 'message_model.dart';

part 'conversation_model.g.dart';

@HiveType(typeId: 2)
class ConversationModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  final List<MessageModel> messages;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  ConversationModel({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConversationModel.create() {
    final now = DateTime.now();
    return ConversationModel(
      id: now.microsecondsSinceEpoch.toString(),
      title: 'New Chat',
      messages: [],
      createdAt: now,
      updatedAt: now,
    );
  }

  String get preview {
    if (messages.isEmpty) return 'No messages yet';
    final last = messages.last;
    return last.content.length > 60
        ? '${last.content.substring(0, 60)}...'
        : last.content;
  }

  ConversationModel copyWith({
    String? title,
    List<MessageModel>? messages,
    DateTime? updatedAt,
  }) =>
      ConversationModel(
        id: id,
        title: title ?? this.title,
        messages: messages ?? this.messages,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
