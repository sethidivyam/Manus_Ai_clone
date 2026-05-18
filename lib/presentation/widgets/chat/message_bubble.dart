import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/haptic_service.dart';
import '../../../data/models/message_model.dart';
import '../../../theme/theme_extensions.dart';
import 'markdown_renderer.dart';
import 'streaming_cursor.dart';

class MessageBubble extends StatefulWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isLatest,
    this.onRegenerate,
    this.onEdit,
    this.onRetry,
  });

  final MessageModel message;
  final bool isLatest;
  final VoidCallback? onRegenerate;
  final void Function(String newContent)? onEdit;
  final VoidCallback? onRetry;

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  bool _showActions = false;
  bool _copied = false;

  bool get isUser => widget.message.role == MessageRole.user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onLongPress: () {
          if (widget.message.isStreaming) return;
          HapticService.medium();
          setState(() => _showActions = !_showActions);
        },
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            _buildBubble(context),
            if (_showActions && !widget.message.isStreaming)
              _buildActionBar(context)
                  .animate()
                  .scale(
                    begin: const Offset(0.9, 0.9),
                    duration: 200.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 150.ms),
          ],
        ),
      ),
    ).animate().scale(
          begin: const Offset(0.92, 0.92),
          end: const Offset(1.0, 1.0),
          duration: AppConstants.bubbleEntranceDuration,
          curve: Curves.easeOutBack,
        ).fadeIn(
          duration: Duration(
            milliseconds:
                AppConstants.bubbleEntranceDuration.inMilliseconds - 50,
          ),
        );
  }

  Widget _buildBubble(BuildContext context) {
    final chatTheme = context.chatTheme;
    final maxWidth = context.screenWidth * AppConstants.bubbleMaxWidthFraction;

    if (isUser) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: chatTheme.userBubbleColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            widget.message.content,
            style: context.textTheme.bodyMedium?.copyWith(
              color: chatTheme.userBubbleTextColor,
              height: 1.5,
            ),
          ),
        ),
      );
    }

    if (widget.message.hasError) {
      return _ErrorBubble(
        message: widget.message.errorMessage ?? 'Error',
        onRetry: widget.onRetry,
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.message.content.isNotEmpty)
              MarkdownRenderer(
                data: widget.message.content,
                textColor: chatTheme.assistantBubbleTextColor,
              ),
            if (widget.message.isStreaming) ...[
              const SizedBox(height: 4),
              const StreamingCursor(),
            ],
            if (widget.message.isStopped) ...[
              const SizedBox(height: 8),
              _StoppedBadge(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 6,
        left: isUser ? 0 : 4,
        right: isUser ? 4 : 0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ActionChip(
            icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
            label: _copied ? 'Copied' : 'Copy',
            onTap: () => _copyContent(context),
            isSuccess: _copied,
          ),
          if (!isUser && widget.isLatest && widget.onRegenerate != null) ...[
            const SizedBox(width: 6),
            _ActionChip(
              icon: Icons.refresh_rounded,
              label: 'Regenerate',
              onTap: () {
                setState(() => _showActions = false);
                widget.onRegenerate!();
              },
            ),
          ],
          if (isUser && widget.onEdit != null) ...[
            const SizedBox(width: 6),
            _ActionChip(
              icon: Icons.edit_rounded,
              label: 'Edit',
              onTap: () {
                setState(() => _showActions = false);
                _showEditSheet(context);
              },
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _copyContent(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: widget.message.content));
    await HapticService.success();
    setState(() => _copied = true);
    await Future.delayed(AppConstants.copyRevertDuration);
    if (mounted) setState(() => _copied = false);
  }

  void _showEditSheet(BuildContext context) {
    final editCtrl =
        TextEditingController(text: widget.message.content);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: _EditMessageSheet(
          controller: editCtrl,
          onSubmit: (text) {
            Navigator.pop(ctx);
            widget.onEdit?.call(text);
          },
        ),
      ),
    );
  }
}

// ── Stopped badge ─────────────────────────────────────────────────────────────

class _StoppedBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.stop_circle_outlined, size: 13, color: cs.secondary),
          const SizedBox(width: 5),
          Text(
            'Stopped',
            style: TextStyle(
              color: cs.secondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Edit message sheet ────────────────────────────────────────────────────────

class _EditMessageSheet extends StatelessWidget {
  const _EditMessageSheet(
      {required this.controller, required this.onSubmit});
  final TextEditingController controller;
  final void Function(String) onSubmit;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 4,
          margin: const EdgeInsets.only(top: 12, bottom: 12),
          decoration: BoxDecoration(
            color: cs.outline,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Edit message',
              style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cs.outline),
          ),
          child: TextField(
            controller: controller,
            autofocus: true,
            maxLines: null,
            style: TextStyle(color: cs.onSurface, fontSize: 15, height: 1.5),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text('Cancel',
                        style: TextStyle(color: cs.onSurface, fontSize: 15)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) onSubmit(text);
                  },
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: cs.onSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text('Send',
                        style: TextStyle(
                            color: cs.surface,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ── Action chip ───────────────────────────────────────────────────────────────

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSuccess = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSuccess
              ? const Color(0xFF22C55E).withValues(alpha: 0.1)
              : context.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSuccess
                ? const Color(0xFF22C55E).withValues(alpha: 0.3)
                : context.colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                key: ValueKey(icon),
                size: 14,
                color: isSuccess
                    ? const Color(0xFF22C55E)
                    : context.colorScheme.secondary,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                color: isSuccess
                    ? const Color(0xFF22C55E)
                    : context.colorScheme.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error bubble ──────────────────────────────────────────────────────────────

class _ErrorBubble extends StatelessWidget {
  const _ErrorBubble({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.colorScheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.colorScheme.error.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded,
              size: 16, color: context.colorScheme.error),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: context.textTheme.bodySmall
                  ?.copyWith(color: context.colorScheme.error),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: context.colorScheme.error.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Retry',
                  style: TextStyle(
                    color: context.colorScheme.error,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
