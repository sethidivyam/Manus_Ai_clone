import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/haptic_service.dart';
import '../../../theme/theme_extensions.dart';

class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.isStreaming,
    required this.onSend,
    required this.onStop,
    required this.isEmpty,
  });

  final bool isStreaming;
  final void Function(String) onSend;
  final VoidCallback onStop;
  final bool isEmpty;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isStreaming) return;
    _controller.clear();
    setState(() => _hasText = false);
    HapticService.light();
    widget.onSend(text);
  }

  void _stop() {
    HapticService.medium();
    widget.onStop();
  }

  @override
  Widget build(BuildContext context) {
    final chatTheme = context.chatTheme;
    final bottom = context.bottomPadding;

    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, 12, bottom > 0 ? bottom : 12),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: context.colorScheme.outline.withValues(alpha: 0.15),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: context.screenHeight * 0.25,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: chatTheme.inputBackgroundColor,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: context.colorScheme.outline.withValues(alpha: 0.2),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        style: context.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: 'Message Manus...',
                          hintStyle: context.textTheme.bodyMedium?.copyWith(
                            color: context.colorScheme.secondary
                                .withValues(alpha: 0.5),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _SendStopButton(
            isStreaming: widget.isStreaming,
            hasText: _hasText,
            onSend: _send,
            onStop: _stop,
          ),
        ],
      ),
    );
  }
}

class _SendStopButton extends StatefulWidget {
  const _SendStopButton({
    required this.isStreaming,
    required this.hasText,
    required this.onSend,
    required this.onStop,
  });

  final bool isStreaming;
  final bool hasText;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  State<_SendStopButton> createState() => _SendStopButtonState();
}

class _SendStopButtonState extends State<_SendStopButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_SendStopButton old) {
    super.didUpdateWidget(old);
    if (widget.isStreaming && !old.isStreaming) {
      _controller.forward();
    } else if (!widget.isStreaming && old.isStreaming) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSend = widget.hasText && !widget.isStreaming;
    final showStop = widget.isStreaming;

    return GestureDetector(
      onTap: showStop ? widget.onStop : (canSend ? widget.onSend : null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: showStop
              ? context.colorScheme.onSurface
              : canSend
                  ? context.colorScheme.onSurface
                  : context.colorScheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: showStop
              ? Icon(
                  Icons.stop_rounded,
                  key: const ValueKey('stop'),
                  size: 18,
                  color: context.colorScheme.surface,
                )
              : Icon(
                  Icons.arrow_upward_rounded,
                  key: const ValueKey('send'),
                  size: 18,
                  color: canSend
                      ? context.colorScheme.surface
                      : context.colorScheme.secondary.withValues(alpha: 0.4),
                ),
        ),
      ),
    )
        .animate(target: canSend || showStop ? 1 : 0)
        .scaleXY(begin: 0.9, end: 1.0, duration: 200.ms, curve: Curves.easeOutBack);
  }
}
