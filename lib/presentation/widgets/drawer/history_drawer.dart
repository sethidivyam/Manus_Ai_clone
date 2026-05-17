import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/utils/haptic_service.dart';
import '../../../data/models/conversation_model.dart';
import '../../providers/chat_provider.dart';

class HistoryDrawer extends ConsumerStatefulWidget {
  const HistoryDrawer({
    super.key,
    required this.onNewChat,
    required this.onSelectConversation,
    this.activeConversationId,
  });

  final VoidCallback onNewChat;
  final void Function(String) onSelectConversation;
  final String? activeConversationId;

  @override
  ConsumerState<HistoryDrawer> createState() => _HistoryDrawerState();
}

class _HistoryDrawerState extends ConsumerState<HistoryDrawer> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(filteredConversationsProvider);

    return Drawer(
      width: 300,
      backgroundColor: context.colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(0)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeader(
              isSearching: _isSearching,
              searchController: _searchController,
              onNewChat: widget.onNewChat,
              onToggleSearch: () {
                setState(() {
                  _isSearching = !_isSearching;
                  if (!_isSearching) {
                    _searchController.clear();
                    ref
                        .read(conversationSearchQueryProvider.notifier)
                        .state = '';
                  }
                });
              },
              onSearchChanged: (q) {
                ref.read(conversationSearchQueryProvider.notifier).state = q;
              },
            ),
            Expanded(
              child: conversations.isEmpty
                  ? _EmptyState(isSearching: _isSearching)
                  : _ConversationList(
                      conversations: conversations,
                      activeId: widget.activeConversationId,
                      onSelect: widget.onSelectConversation,
                      onDelete: (id) async {
                        await HapticService.medium();
                        await ref
                            .read(conversationListProvider.notifier)
                            .deleteConversation(id);
                      },
                    ),
            ),
            _DrawerFooter(),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({
    required this.isSearching,
    required this.searchController,
    required this.onNewChat,
    required this.onToggleSearch,
    required this.onSearchChanged,
  });

  final bool isSearching;
  final TextEditingController searchController;
  final VoidCallback onNewChat;
  final VoidCallback onToggleSearch;
  final void Function(String) onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Conversations',
                  style: context.textTheme.titleMedium,
                ),
              ),
              _IconBtn(
                icon: isSearching
                    ? Icons.close_rounded
                    : Icons.search_rounded,
                onTap: onToggleSearch,
              ),
              _IconBtn(
                icon: Icons.add_rounded,
                onTap: onNewChat,
              ),
            ],
          ),
          if (isSearching) ...[
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: context.colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: context.colorScheme.outline.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  Icon(
                    Icons.search_rounded,
                    size: 16,
                    color: context.colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      autofocus: true,
                      onChanged: onSearchChanged,
                      style: context.textTheme.bodySmall,
                      decoration: InputDecoration(
                        hintText: 'Search conversations...',
                        hintStyle: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.secondary
                              .withValues(alpha: 0.5),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 200.ms)
                .slideY(begin: -0.2, end: 0, curve: Curves.easeOutCubic),
          ],
        ],
      ),
    );
  }
}

class _ConversationList extends StatelessWidget {
  const _ConversationList({
    required this.conversations,
    required this.activeId,
    required this.onSelect,
    required this.onDelete,
  });

  final List<ConversationModel> conversations;
  final String? activeId;
  final void Function(String) onSelect;
  final void Function(String) onDelete;

  Map<String, List<ConversationModel>> _grouped() {
    final map = <String, List<ConversationModel>>{};
    for (final c in conversations) {
      final label = c.updatedAt.groupLabel;
      map.putIfAbsent(label, () => []).add(c);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final groups = _grouped();
    final groupOrder = ['Today', 'Yesterday', 'This Week', 'Older'];

    final items = <Widget>[];
    for (final label in groupOrder) {
      final group = groups[label];
      if (group == null || group.isEmpty) continue;

      items.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            label,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.secondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

      for (final conversation in group) {
        items.add(
          _ConversationTile(
            key: ValueKey(conversation.id),
            conversation: conversation,
            isActive: conversation.id == activeId,
            onTap: () => onSelect(conversation.id),
            onDelete: () => onDelete(conversation.id),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: items,
    );
  }
}

class _ConversationTile extends StatefulWidget {
  const _ConversationTile({
    super.key,
    required this.conversation,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  final ConversationModel conversation;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  State<_ConversationTile> createState() => _ConversationTileState();
}

class _ConversationTileState extends State<_ConversationTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss_${widget.conversation.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => widget.onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: context.colorScheme.error.withValues(alpha: 0.15),
        child: Icon(
          Icons.delete_outline_rounded,
          color: context.colorScheme.error,
          size: 20,
        ),
      ),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: widget.isActive
                ? context.colorScheme.surface
                : _isPressed
                    ? context.colorScheme.surface.withValues(alpha: 0.5)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.conversation.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        fontWeight: widget.isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.conversation.preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                widget.conversation.updatedAt.chatTimestamp,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colorScheme.secondary.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isSearching});
  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSearching
                ? Icons.search_off_rounded
                : Icons.chat_bubble_outline_rounded,
            size: 32,
            color: context.colorScheme.secondary.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 12),
          Text(
            isSearching ? 'No results found' : 'No conversations yet',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerFooter extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: ListTile(
        onTap: () {
          Navigator.pop(context);
          context.pushNamed('settings');
        },
        leading: Icon(
          Icons.settings_outlined,
          size: 18,
          color: context.colorScheme.secondary,
        ),
        title: Text(
          'Settings',
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurface,
          ),
        ),
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: context.colorScheme.secondary),
      ),
    );
  }
}
