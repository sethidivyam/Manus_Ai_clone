import 'package:flutter/material.dart';

import '../../../core/utils/haptic_service.dart';
import '../../../theme/theme_extensions.dart';

class ManusComposer extends StatefulWidget {
  const ManusComposer({
    super.key,
    required this.isStreaming,
    required this.onSend,
    required this.onStop,
  });

  final bool isStreaming;
  final void Function(String) onSend;
  final VoidCallback onStop;

  @override
  State<ManusComposer> createState() => _ManusComposerState();
}

class _ManusComposerState extends State<ManusComposer> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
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

  void _showAttachSheet() {
    HapticService.light();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AttachSheet(),
    );
  }

  void _showConnectorsSheet() {
    HapticService.light();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      builder: (_) => const _ConnectorsSheet(),
    );
  }

  void _showModeSheet() {
    HapticService.light();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _ModeSheet(),
    );
  }

  void _showVoiceSheet() {
    HapticService.light();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _VoiceSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 20),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outline, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 120),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                maxLines: null,
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 15,
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: 'Assign a task or ask anything',
                  hintStyle: TextStyle(
                    color: cs.secondary,
                    fontSize: 15,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: (_) => _send(),
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Row(
              children: [
                _ActionBtn(icon: Icons.add_rounded, onTap: _showAttachSheet),
                const SizedBox(width: 2),
                _ActionBtn(
                    icon: Icons.cable_rounded, onTap: _showConnectorsSheet),
                const Spacer(),
                _ActionBtn(
                    icon: Icons.chat_bubble_outline_rounded,
                    onTap: _showModeSheet),
                const SizedBox(width: 2),
                _ActionBtn(icon: Icons.mic_outlined, onTap: _showVoiceSheet),
                const SizedBox(width: 6),
                _SendButton(
                  hasText: _hasText,
                  isStreaming: widget.isStreaming,
                  onSend: _send,
                  onStop: _stop,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Sheets ─────────────────────────────────────────────────────────────

class _AttachSheet extends StatelessWidget {
  const _AttachSheet();

  static const _options = [
    (Icons.folder_outlined, 'Browse Files', 'Documents, PDFs, and more'),
    (Icons.photo_library_outlined, 'Photo Library', 'Images from your gallery'),
    (Icons.camera_alt_outlined, 'Camera', 'Take a photo or video'),
    (Icons.link_rounded, 'Web URL', 'Attach a link or webpage'),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Attach',
              style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ),
        ..._options.map((opt) => _SheetTile(
              icon: opt.$1,
              title: opt.$2,
              subtitle: opt.$3,
              onTap: () => Navigator.pop(context),
            )),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _ConnectorsSheet extends StatelessWidget {
  const _ConnectorsSheet();

  static const _connectors = [
    (Icons.code_rounded, 'GitHub', 'Access repositories and code'),
    (Icons.email_outlined, 'Gmail', 'Read and send emails'),
    (Icons.book_outlined, 'Notion', 'Access notes and pages'),
    (Icons.chat_outlined, 'Slack', 'Send and read messages'),
    (Icons.drive_folder_upload_outlined, 'Google Drive', 'Access your files'),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Connect Tools',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Give Manus access to your tools and services.',
                style: TextStyle(color: cs.secondary, fontSize: 13),
              ),
            ),
          ),
          ..._connectors.map((c) => _ConnectorTile(
                icon: c.$1,
                name: c.$2,
                description: c.$3,
              )),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _ModeSheet extends StatefulWidget {
  const _ModeSheet();

  @override
  State<_ModeSheet> createState() => _ModeSheetState();
}

class _ModeSheetState extends State<_ModeSheet> {
  int _selected = 0;

  void _select(int index) {
    setState(() => _selected = index);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Mode',
              style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ),
        _ModeOption(
          title: 'Chat',
          description: 'Have a natural conversation with Manus.',
          icon: Icons.chat_bubble_outline_rounded,
          isSelected: _selected == 0,
          onTap: () => _select(0),
        ),
        Container(
          height: 0.5,
          color: cs.outline,
          margin: const EdgeInsets.symmetric(horizontal: 20),
        ),
        _ModeOption(
          title: 'Agent',
          description: 'Let Manus execute complex tasks autonomously.',
          icon: Icons.smart_toy_outlined,
          isSelected: _selected == 1,
          isPro: true,
          onTap: () => _select(1),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _VoiceSheet extends StatelessWidget {
  const _VoiceSheet();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        const SizedBox(height: 20),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.mic_rounded, color: cs.onSurface, size: 32),
        ),
        const SizedBox(height: 16),
        Text(
          'Voice Input',
          style: TextStyle(
              color: cs.onSurface, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Coming soon in a future update.',
          style: TextStyle(color: cs.secondary, fontSize: 14),
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                'Dismiss',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ── Shared sheet components ───────────────────────────────────────────────────

class _SheetHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 4,
      margin: const EdgeInsets.only(top: 12, bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.outline,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _SheetTile extends StatelessWidget {
  const _SheetTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      splashColor: cs.onSurface.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: cs.onSurface, size: 22),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(
                        color: cs.secondary, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectorTile extends StatefulWidget {
  const _ConnectorTile({
    required this.icon,
    required this.name,
    required this.description,
  });
  final IconData icon;
  final String name;
  final String description;

  @override
  State<_ConnectorTile> createState() => _ConnectorTileState();
}

class _ConnectorTileState extends State<_ConnectorTile> {
  bool _connected = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(widget.icon, color: cs.onSurface, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name,
                    style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
                Text(widget.description,
                    style: TextStyle(color: cs.secondary, fontSize: 12)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _connected = !_connected),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _connected
                    ? context.chatTheme.accentColor.withValues(alpha: 0.15)
                    : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _connected ? 'Connected' : 'Connect',
                style: TextStyle(
                  color: _connected
                      ? context.chatTheme.accentColor
                      : cs.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.title,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.isPro = false,
  });
  final String title;
  final String description;
  final IconData icon;
  final bool isSelected;
  final bool isPro;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      splashColor: cs.onSurface.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: cs.onSurface, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title,
                          style: TextStyle(
                              color: cs.onSurface,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      if (isPro) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: context.chatTheme.accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('Pro',
                              style: TextStyle(
                                  color: context.chatTheme.accentColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(description,
                      style: TextStyle(
                          color: cs.secondary, fontSize: 13)),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_rounded, color: cs.onSurface, size: 20),
          ],
        ),
      ),
    );
  }
}

// ── Action button & send button ───────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: Theme.of(context).colorScheme.secondary, size: 22),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.hasText,
    required this.isStreaming,
    required this.onSend,
    required this.onStop,
  });

  final bool hasText;
  final bool isStreaming;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final active = hasText || isStreaming;

    return GestureDetector(
      onTap: isStreaming ? onStop : (hasText ? onSend : null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: active ? cs.onSurface : cs.surfaceContainerHighest,
          shape: BoxShape.circle,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: isStreaming
              ? Icon(Icons.stop_rounded,
                  key: const ValueKey('stop'),
                  size: 18,
                  color: active ? cs.surface : cs.secondary)
              : Icon(Icons.arrow_upward_rounded,
                  key: const ValueKey('send'),
                  size: 18,
                  color: active ? cs.surface : cs.secondary),
        ),
      ),
    );
  }
}
