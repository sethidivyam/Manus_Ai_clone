import 'package:flutter/material.dart';

@immutable
class ChatThemeExtension extends ThemeExtension<ChatThemeExtension> {
  const ChatThemeExtension({
    required this.userBubbleColor,
    required this.userBubbleTextColor,
    required this.assistantBubbleColor,
    required this.assistantBubbleTextColor,
    required this.inputBackgroundColor,
    required this.codeBackgroundColor,
    required this.accentColor,
    required this.borderColor,
    required this.surfaceVariantColor,
  });

  final Color userBubbleColor;
  final Color userBubbleTextColor;
  final Color assistantBubbleColor;
  final Color assistantBubbleTextColor;
  final Color inputBackgroundColor;
  final Color codeBackgroundColor;
  final Color accentColor;
  final Color borderColor;
  final Color surfaceVariantColor;

  @override
  ChatThemeExtension copyWith({
    Color? userBubbleColor,
    Color? userBubbleTextColor,
    Color? assistantBubbleColor,
    Color? assistantBubbleTextColor,
    Color? inputBackgroundColor,
    Color? codeBackgroundColor,
    Color? accentColor,
    Color? borderColor,
    Color? surfaceVariantColor,
  }) =>
      ChatThemeExtension(
        userBubbleColor: userBubbleColor ?? this.userBubbleColor,
        userBubbleTextColor: userBubbleTextColor ?? this.userBubbleTextColor,
        assistantBubbleColor:
            assistantBubbleColor ?? this.assistantBubbleColor,
        assistantBubbleTextColor:
            assistantBubbleTextColor ?? this.assistantBubbleTextColor,
        inputBackgroundColor:
            inputBackgroundColor ?? this.inputBackgroundColor,
        codeBackgroundColor: codeBackgroundColor ?? this.codeBackgroundColor,
        accentColor: accentColor ?? this.accentColor,
        borderColor: borderColor ?? this.borderColor,
        surfaceVariantColor: surfaceVariantColor ?? this.surfaceVariantColor,
      );

  @override
  ChatThemeExtension lerp(ChatThemeExtension? other, double t) {
    if (other == null) return this;
    return ChatThemeExtension(
      userBubbleColor: Color.lerp(userBubbleColor, other.userBubbleColor, t)!,
      userBubbleTextColor:
          Color.lerp(userBubbleTextColor, other.userBubbleTextColor, t)!,
      assistantBubbleColor:
          Color.lerp(assistantBubbleColor, other.assistantBubbleColor, t)!,
      assistantBubbleTextColor: Color.lerp(
          assistantBubbleTextColor, other.assistantBubbleTextColor, t)!,
      inputBackgroundColor:
          Color.lerp(inputBackgroundColor, other.inputBackgroundColor, t)!,
      codeBackgroundColor:
          Color.lerp(codeBackgroundColor, other.codeBackgroundColor, t)!,
      accentColor: Color.lerp(accentColor, other.accentColor, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      surfaceVariantColor:
          Color.lerp(surfaceVariantColor, other.surfaceVariantColor, t)!,
    );
  }
}

extension ChatThemeContext on BuildContext {
  ChatThemeExtension get chatTheme =>
      Theme.of(this).extension<ChatThemeExtension>()!;
}
