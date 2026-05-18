import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/extensions/date_extensions.dart';
import '../../../data/models/conversation_model.dart';
import '../../providers/chat_provider.dart';
import '../../../routing/routes.dart';

enum _ConvoFilter { all, agent, scheduled, favorites }

final _filterProvider = StateProvider<_ConvoFilter>((_) => _ConvoFilter.all);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isSearching = false;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchCtrl.clear();
        _searchQuery = '';
      }
    });
  }

  void _openChat(String id) =>
      context.pushNamed(AppRoutes.chatName, pathParameters: {'chatId': id});

  void _newChat() =>
      _openChat(DateTime.now().microsecondsSinceEpoch.toString());

  void _openMore() => context.pushNamed(AppRoutes.moreName);

  List<ConversationModel> _filtered(List<ConversationModel> all) {
    if (_searchQuery.trim().isEmpty) return all;
    final q = _searchQuery.trim().toLowerCase();
    return all.where((c) =>
        c.title.toLowerCase().contains(q) ||
        c.preview.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(conversationListProvider);
    final filter = ref.watch(_filterProvider);
    final filtered = _filtered(conversations);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _isSearching
                  ? _SearchBar(
                      key: const ValueKey('search'),
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      onClose: _toggleSearch,
                    )
                  : _TopBar(
                      key: const ValueKey('topbar'),
                      onProfileTap: _openMore,
                      onSearchTap: _toggleSearch,
                      onLibraryTap: () => _openMore(),
                    ),
            ),
            const SizedBox(height: 6),
            if (!_isSearching)
              _FilterTabs(
                selected: filter,
                onSelect: (f) =>
                    ref.read(_filterProvider.notifier).state = f,
              ),
            if (!_isSearching) const SizedBox(height: 4),
            Expanded(
              child: _isSearching
                  ? _SearchResults(
                      conversations: filtered,
                      query: _searchQuery,
                      onTap: _openChat,
                    )
                  : RefreshIndicator(
                      onRefresh: () async =>
                          ref.read(conversationListProvider.notifier).refresh(),
                      color: Theme.of(context).colorScheme.onSurface,
                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      strokeWidth: 1.5,
                      child: _ConversationList(
                        conversations: conversations,
                        filter: filter,
                        onTap: _openChat,
                        onNewAgent: _newChat,
                        onDelete: (id) => ref
                            .read(conversationListProvider.notifier)
                            .deleteConversation(id),
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: _NewChatFab(onTap: _newChat),
    );
  }
}

// ── Top bar ───────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({
    super.key,
    required this.onProfileTap,
    required this.onSearchTap,
    required this.onLibraryTap,
  });
  final VoidCallback onProfileTap;
  final VoidCallback onSearchTap;
  final VoidCallback onLibraryTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
      child: Row(
        children: [
          _IconBtn(icon: Icons.person_outline_rounded, onTap: onProfileTap),
          Expanded(
            child: Center(
              child: Text(
                'manus',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          _IconBtn(icon: Icons.library_books_outlined, onTap: onLibraryTap),
          _IconBtn(icon: Icons.search_rounded, onTap: onSearchTap),
        ],
      ),
    );
  }
}

// ── Search bar (replaces top bar) ─────────────────────────────────────────────

class _SearchBar extends StatefulWidget {
  const _SearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClose,
  });
  final TextEditingController controller;
  final void Function(String) onChanged;
  final VoidCallback onClose;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => FocusScope.of(context).requestFocus(FocusNode()));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Theme.of(context).colorScheme.outline),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search_rounded,
                      color: Theme.of(context).colorScheme.secondary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      autofocus: true,
                      onChanged: widget.onChanged,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Search conversations…',
                        hintStyle: TextStyle(color: Theme.of(context).colorScheme.secondary),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 0),
                      ),
                    ),
                  ),
                  if (widget.controller.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        widget.controller.clear();
                        widget.onChanged('');
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.close_rounded,
                            color: Theme.of(context).colorScheme.secondary, size: 16),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: widget.onClose,
            child: const Text(
              'Cancel',
              style: TextStyle(
                  color: Color(0xFF4A9EFF),
                  fontSize: 15,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 180.ms).slideX(begin: 0.05, end: 0);
  }
}

// ── Search results ────────────────────────────────────────────────────────────

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.conversations,
    required this.query,
    required this.onTap,
  });
  final List<ConversationModel> conversations;
  final String query;
  final void Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    if (query.trim().isEmpty) {
      return Center(
        child: Text(
          'Type to search conversations',
          style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontSize: 14),
        ),
      );
    }
    if (conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                color: Theme.of(context).colorScheme.secondary, size: 40),
            const SizedBox(height: 12),
            Text(
              'No results for "$query"',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary, fontSize: 14),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: conversations.length,
      itemBuilder: (context, i) {
        final c = conversations[i];
        return _ConversationTile(
          key: ValueKey(c.id),
          conversation: c,
          onTap: () => onTap(c.id),
          onDelete: () {},
        ).animate(delay: Duration(milliseconds: 30 * i)).fadeIn(duration: 200.ms);
      },
    );
  }
}

// ── Filter tabs ───────────────────────────────────────────────────────────────

class _FilterTabs extends StatelessWidget {
  const _FilterTabs({required this.selected, required this.onSelect});
  final _ConvoFilter selected;
  final void Function(_ConvoFilter) onSelect;

  static const _tabs = [
    ('All', _ConvoFilter.all),
    ('Agent', _ConvoFilter.agent),
    ('Scheduled', _ConvoFilter.scheduled),
    ('Favorites', _ConvoFilter.favorites),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: _tabs.map((tab) {
          final isSel = selected == tab.$2;
          return GestureDetector(
            onTap: () => onSelect(tab.$2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 4),
              padding: EdgeInsets.symmetric(
                  horizontal: isSel ? 14 : 8, vertical: 7),
              decoration: BoxDecoration(
                color: isSel
                    ? Theme.of(context).colorScheme.surfaceContainerHighest
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tab.$1,
                style: TextStyle(
                  color: isSel
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.secondary,
                  fontSize: 14,
                  fontWeight:
                      isSel ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Icon button ───────────────────────────────────────────────────────────────

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: Theme.of(context).colorScheme.onSurface, size: 24),
      ),
    );
  }
}

// ── Conversation list ─────────────────────────────────────────────────────────

class _ConversationList extends StatelessWidget {
  const _ConversationList({
    required this.conversations,
    required this.filter,
    required this.onTap,
    required this.onNewAgent,
    required this.onDelete,
  });

  final List<ConversationModel> conversations;
  final _ConvoFilter filter;
  final void Function(String) onTap;
  final VoidCallback onNewAgent;
  final void Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    if (filter == _ConvoFilter.scheduled) {
      return _EmptyFilterState(
        icon: Icons.schedule_outlined,
        title: 'No scheduled tasks',
        subtitle: 'Tasks you schedule will appear here.',
      );
    }
    if (filter == _ConvoFilter.favorites) {
      return _EmptyFilterState(
        icon: Icons.star_border_rounded,
        title: 'No favorites yet',
        subtitle: 'Star a conversation to add it here.',
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        _AgentItem(onTap: onNewAgent)
            .animate()
            .fadeIn(duration: 300.ms),
        if (filter == _ConvoFilter.all && conversations.isNotEmpty) ...[
          Container(
            height: 0.5,
            color: Theme.of(context).colorScheme.outline,
            margin: const EdgeInsets.symmetric(vertical: 4),
          ),
          ...conversations.asMap().entries.map((e) {
            final c = e.value;
            return _ConversationTile(
              key: ValueKey(c.id),
              conversation: c,
              onTap: () => onTap(c.id),
              onDelete: () => onDelete(c.id),
            )
                .animate(delay: Duration(milliseconds: 40 * e.key))
                .fadeIn(duration: 280.ms);
          }),
        ],
        if (filter == _ConvoFilter.agent)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Center(
              child: Text(
                'No agent conversations yet',
                style:
                    TextStyle(color: Color(0xFF555555), fontSize: 13),
              ),
            ),
          ),
        const SizedBox(height: 100),
      ],
    );
  }
}

class _EmptyFilterState extends StatelessWidget {
  const _EmptyFilterState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.secondary, size: 40),
          const SizedBox(height: 14),
          Text(title,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text(subtitle,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary, fontSize: 13),
              textAlign: TextAlign.center),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _AgentItem extends StatelessWidget {
  const _AgentItem({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.smart_toy_outlined,
                  color: Theme.of(context).colorScheme.onSurface, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Agent',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text('Claim your personalized agent',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
    required this.onDelete,
  });

  final ConversationModel conversation;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey('dismiss_${conversation.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.withValues(alpha: 0.12),
        child: const Icon(Icons.delete_outline_rounded,
            color: Colors.red, size: 20),
      ),
      child: GestureDetector(
        onTap: onTap,
        onLongPress: () => _showContextMenu(context, ref),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.chat_bubble_outline_rounded,
                    color: Theme.of(context).colorScheme.onSurface, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      conversation.preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                conversation.updatedAt.chatTimestamp,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ConversationContextMenu(
        title: conversation.title,
        onRename: () {
          Navigator.pop(context);
          _showRenameDialog(context, ref);
        },
        onDelete: () {
          Navigator.pop(context);
          onDelete();
        },
      ),
    );
  }

  void _showRenameDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController(text: conversation.title);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text('Rename',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 17)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: 'Conversation name',
            hintStyle: TextStyle(color: Theme.of(context).colorScheme.secondary),
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Theme.of(context).colorScheme.outline)),
            focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF4A9EFF))),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
          ),
          TextButton(
            onPressed: () {
              final title = ctrl.text.trim();
              if (title.isNotEmpty) {
                ref
                    .read(conversationListProvider.notifier)
                    .renameConversation(conversation.id, title);
              }
              Navigator.pop(context);
            },
            child: const Text('Save',
                style: TextStyle(color: Color(0xFF4A9EFF))),
          ),
        ],
      ),
    );
  }
}

class _ConversationContextMenu extends StatelessWidget {
  const _ConversationContextMenu({
    required this.title,
    required this.onRename,
    required this.onDelete,
  });
  final String title;
  final VoidCallback onRename;
  final VoidCallback onDelete;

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
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        _ContextOption(
            icon: Icons.edit_outlined,
            label: 'Rename',
            onTap: onRename),
        Container(
            height: 0.5,
            color: Theme.of(context).colorScheme.outline,
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        _ContextOption(
            icon: Icons.push_pin_outlined,
            label: 'Pin',
            onTap: () => Navigator.pop(context)),
        Container(
            height: 0.5,
            color: Theme.of(context).colorScheme.outline,
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        _ContextOption(
            icon: Icons.archive_outlined,
            label: 'Archive',
            onTap: () => Navigator.pop(context)),
        Container(
            height: 0.5,
            color: Theme.of(context).colorScheme.outline,
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        _ContextOption(
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            color: Colors.red,
            onTap: onDelete),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _ContextOption extends StatelessWidget {
  const _ContextOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      splashColor: c.withValues(alpha: 0.05),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: c, size: 20),
            const SizedBox(width: 14),
            Text(label, style: TextStyle(color: c, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

// ── FAB ───────────────────────────────────────────────────────────────────────

class _NewChatFab extends StatelessWidget {
  const _NewChatFab({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        margin: const EdgeInsets.only(bottom: 6, right: 2),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurface,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x50000000),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Icon(Icons.add_comment_outlined,
            color: Theme.of(context).colorScheme.surface, size: 22),
      ),


    );
  }
}
