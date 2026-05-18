import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models/message_model.dart';
import '../../../routing/routes.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/chat/message_bubble.dart';
import '../../widgets/chat/manus_composer.dart';

// ── Model enum ────────────────────────────────────────────────────────────────

enum _ManusModel {
  max('Manus 1.6 Max', 'High-performance agent designed for complex tasks.', true),
  standard('Manus 1.6', 'Versatile agent capable of handling most tasks.', true),
  lite('Manus 1.6 Lite', 'A lightweight agent for everyday tasks.', false);

  const _ManusModel(this.label, this.description, this.isPro);
  final String label;
  final String description;
  final bool isPro;
}

final _modelProvider =
    StateProviderFamily<_ManusModel, String>((_, id) => _ManusModel.lite);

// ── Screen ────────────────────────────────────────────────────────────────────

class ManusChatScreen extends ConsumerStatefulWidget {
  const ManusChatScreen({super.key, required this.conversationId});
  final String conversationId;

  @override
  ConsumerState<ManusChatScreen> createState() => _ManusChatScreenState();
}

class _ManusChatScreenState extends ConsumerState<ManusChatScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showGetStarted = true;
  bool _isAtBottom = true;
  bool _showJumpToLatest = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final fromBottom = pos.maxScrollExtent - pos.pixels;
    final atBottom = fromBottom < 60;
    if (atBottom != _isAtBottom) {
      setState(() => _isAtBottom = atBottom);
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent + 200,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _jumpToLatest() {
    _scrollToBottom();
    setState(() {
      _isAtBottom = true;
      _showJumpToLatest = false;
    });
  }

  Future<void> _sendMessage(String text) async {
    setState(() => _showGetStarted = false);
    await ref
        .read(chatProvider(widget.conversationId).notifier)
        .sendMessage(text);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _stopStream() =>
      ref.read(chatProvider(widget.conversationId).notifier).stopStream();

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider(widget.conversationId));
    final messages = chatState.messages;
    final isStreaming = chatState.isStreaming;
    final isEmpty = messages.isEmpty;

    ref.listen(chatProvider(widget.conversationId), (prev, next) {
      if (next.isStreaming) {
        if (_isAtBottom) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _scrollToBottom());
        }
        if (!_isAtBottom && !_showJumpToLatest) {
          setState(() => _showJumpToLatest = true);
        }
      } else {
        if (_showJumpToLatest) {
          setState(() => _showJumpToLatest = false);
        }
      }
    });

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _ChatAppBar(conversationId: widget.conversationId),
            if (chatState.error != null)
              _ErrorBanner(
                message: chatState.error!,
                onDismiss: () => ref
                    .read(chatProvider(widget.conversationId).notifier)
                    .clearError(),
              ),
            Expanded(
              child: Stack(
                children: [
                  isEmpty
                      ? const SizedBox.shrink()
                      : _MessageList(
                          messages: messages,
                          scrollController: _scrollController,
                          conversationId: widget.conversationId,
                          isStreaming: isStreaming,
                        ),
                  if (_showJumpToLatest && !isEmpty)
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: _JumpToLatestPill(onTap: _jumpToLatest),
                      ),
                    ).animate().fadeIn(duration: 200.ms).slideY(
                          begin: 0.3,
                          end: 0,
                          curve: Curves.easeOutCubic,
                        ),
                ],
              ),
            ),
            if (isEmpty && _showGetStarted)
              _GetStartedSection(
                onClose: () => setState(() => _showGetStarted = false),
                onSend: _sendMessage,
              ),
            ManusComposer(
              isStreaming: isStreaming,
              onSend: _sendMessage,
              onStop: _stopStream,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Jump to latest pill ───────────────────────────────────────────────────────

class _JumpToLatestPill extends StatelessWidget {
  const _JumpToLatestPill({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          boxShadow: const [
            BoxShadow(
              color: Color(0x50000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.keyboard_arrow_down_rounded,
                color: Colors.white, size: 18),
            SizedBox(width: 4),
            Text(
              'Jump to latest',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── App bar ───────────────────────────────────────────────────────────────────

class _ChatAppBar extends ConsumerWidget {
  const _ChatAppBar({required this.conversationId});
  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(_modelProvider(conversationId));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Icon(Icons.arrow_back_ios_rounded,
                  color: Theme.of(context).colorScheme.onSurface, size: 18),
            ),
          ),
          const SizedBox(width: 2),
          Flexible(
            child: GestureDetector(
              onTap: () => _showModelPicker(context, ref, model),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      model.label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(Icons.keyboard_arrow_down_rounded,
                      color: Theme.of(context).colorScheme.onSurface, size: 20),
                ],
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => context.pushNamed(AppRoutes.upgradeName),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.outline),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('✦',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    '300',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => context.pushNamed(AppRoutes.upgradeName),
            child: Text(
              'Upgrade',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  void _showModelPicker(
      BuildContext context, WidgetRef ref, _ManusModel current) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ModelPickerSheet(
        current: current,
        onSelect: (m) {
          ref.read(_modelProvider(conversationId).notifier).state = m;
          Navigator.pop(context);
        },
      ),
    );
  }
}

// ── Model picker ──────────────────────────────────────────────────────────────

class _ModelPickerSheet extends StatelessWidget {
  const _ModelPickerSheet(
      {required this.current, required this.onSelect});
  final _ManusModel current;
  final void Function(_ManusModel) onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 4,
          margin: const EdgeInsets.only(top: 12, bottom: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outline,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        ..._ManusModel.values.map((model) {
          final isSelected = model == current;
          return Column(
            children: [
              if (model != _ManusModel.values.first)
                Container(
                    height: 0.5,
                    color: Theme.of(context).colorScheme.outline,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 20)),
              InkWell(
                onTap: () => onSelect(model),
                splashColor: Colors.white.withValues(alpha: 0.05),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  model.label,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (model.isPro) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1A3A5C),
                                      borderRadius:
                                          BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'Pro',
                                      style: TextStyle(
                                        color: Color(0xFF5AA0E8),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              model.description,
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.secondary,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(Icons.check_rounded,
                              color: Colors.white, size: 20),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
        const SizedBox(height: 20),
      ],
    );
  }
}

// ── Error banner ──────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onDismiss});
  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: Colors.red, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message,
                style: const TextStyle(color: Colors.red, fontSize: 13)),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: const Icon(Icons.close_rounded,
                color: Colors.red, size: 16),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: -0.3, end: 0);
  }
}

// ── Message list ──────────────────────────────────────────────────────────────

class _MessageList extends ConsumerWidget {
  const _MessageList({
    required this.messages,
    required this.scrollController,
    required this.conversationId,
    required this.isStreaming,
  });

  final List<MessageModel> messages;
  final ScrollController scrollController;
  final String conversationId;
  final bool isStreaming;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(chatProvider(conversationId).notifier);

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isLatest = index == messages.length - 1;
        return MessageBubble(
          key: ValueKey(message.id),
          message: message,
          isLatest: isLatest,
          onRegenerate: isLatest &&
                  message.role == MessageRole.assistant &&
                  !isStreaming
              ? notifier.regenerate
              : null,
          onEdit: message.role == MessageRole.user && !isStreaming
              ? (newContent) =>
                  notifier.editMessage(message.id, newContent)
              : null,
          onRetry: isLatest && message.hasError && !isStreaming
              ? notifier.regenerate
              : null,
        );
      },
    );
  }
}

// ── Get started section ───────────────────────────────────────────────────────

class _GetStartedSection extends StatelessWidget {
  const _GetStartedSection(
      {required this.onClose, required this.onSend});
  final VoidCallback onClose;
  final void Function(String) onSend;

  static const _suggestions = [
    _Suggestion(
      title: 'Develop mobile apps',
      description: 'Design, build, and ship mobile apps with ease.',
      icon: Icons.smartphone_rounded,
    ),
    _Suggestion(
      title: 'Edit image',
      description: 'High-quality image editing powered by smart AI',
      icon: Icons.image_outlined,
    ),
    _Suggestion(
      title: 'Claim your own agent',
      description: 'Distinct identity with memory that grows with you.',
      icon: Icons.smart_toy_outlined,
    ),
    _Suggestion(
      title: 'Analyze data',
      description: 'Turn raw data into meaningful insights instantly.',
      icon: Icons.bar_chart_rounded,
    ),
    _Suggestion(
      title: 'Write content',
      description: 'Craft compelling copy, articles, and creative writing.',
      icon: Icons.edit_note_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: [
              const Text(
                'Get started',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onClose,
                child: const Icon(Icons.close_rounded,
                    color: Color(0xFF777777), size: 20),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms),
        SizedBox(
          height: 108,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16, right: 8),
            itemCount: _suggestions.length,
            itemBuilder: (context, i) {
              return _SuggestionCard(
                suggestion: _suggestions[i],
                onTap: () => onSend(_suggestions[i].title),
              )
                  .animate(delay: Duration(milliseconds: 60 * i))
                  .fadeIn(duration: 250.ms)
                  .slideY(
                    begin: 0.15,
                    end: 0,
                    curve: Curves.easeOutCubic,
                  );
            },
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _Suggestion {
  const _Suggestion(
      {required this.title,
      required this.description,
      required this.icon});
  final String title;
  final String description;
  final IconData icon;
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard(
      {required this.suggestion, required this.onTap});
  final _Suggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 210,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(9),
              ),
              child:
                  Icon(suggestion.icon, color: Theme.of(context).colorScheme.onSurface, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    suggestion.title,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    suggestion.description,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                      fontSize: 11,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
