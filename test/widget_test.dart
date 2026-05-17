import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manus_ai_clone/presentation/widgets/chat/chat_composer.dart';
import 'package:manus_ai_clone/theme/app_theme.dart';

void main() {
  testWidgets('chat composer renders its input prompt', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: const ChatComposer(
            isStreaming: false,
            onSend: _noopSend,
            onStop: _noopStop,
            isEmpty: true,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Message Manus...'), findsOneWidget);
  });
}

void _noopSend(String _) {}
void _noopStop() {}
