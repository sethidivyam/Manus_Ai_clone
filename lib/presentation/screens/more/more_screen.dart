import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../routing/routes.dart';
import '../../../theme/theme_extensions.dart';
import '../../providers/theme_provider.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeModeProvider);
    final themeName = switch (themeMode) {
      ThemeMode.system => 'System',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    _Avatar()
                        .animate()
                        .fadeIn(duration: 300.ms)
                        .scale(
                            begin: const Offset(0.9, 0.9),
                            end: const Offset(1.0, 1.0),
                            curve: Curves.easeOut),
                    const SizedBox(height: 14),
                    Text(
                      'Divyam Sethi',
                      style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.w700),
                    ).animate(delay: 50.ms).fadeIn(duration: 300.ms),
                    const SizedBox(height: 4),
                    Text(
                      'divyamsethi18@gmail.com',
                      style: TextStyle(color: cs.secondary, fontSize: 13),
                    ).animate(delay: 80.ms).fadeIn(duration: 300.ms),
                    const SizedBox(height: 24),
                    _PlanCard(
                      onUpgrade: () =>
                          context.pushNamed(AppRoutes.upgradeName),
                      onCredits: () =>
                          context.pushNamed(AppRoutes.upgradeName),
                    )
                        .animate(delay: 100.ms)
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: 0.06, end: 0),
                    const SizedBox(height: 12),
                    _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.person_outline_rounded,
                        label: 'Account',
                        onTap: () =>
                            context.pushNamed(AppRoutes.accountName),
                      ),
                    ])
                        .animate(delay: 140.ms)
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: 0.06, end: 0),
                    const SizedBox(height: 12),
                    _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.palette_outlined,
                        label: 'Appearance',
                        trailingLabel: themeName,
                        onTap: () => _showAppearanceSheet(context),
                      ),
                    ])
                        .animate(delay: 160.ms)
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: 0.06, end: 0),
                    const SizedBox(height: 12),
                    _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.schedule_outlined,
                        label: 'Scheduled tasks',
                        onTap: () =>
                            _showEmptySheet(context, 'Scheduled Tasks',
                                'No tasks scheduled yet.'),
                      ),
                      _MenuItem(
                        icon: Icons.menu_book_outlined,
                        label: 'Knowledge',
                        onTap: () => _showKnowledgeSheet(context),
                      ),
                      _MenuItem(
                        icon: Icons.mark_email_unread_outlined,
                        label: 'Mail Manus',
                        onTap: () =>
                            _showComingSoonSheet(context, 'Mail Manus'),
                      ),
                      _MenuItem(
                        icon: Icons.storage_outlined,
                        label: 'Data controls',
                        onTap: () =>
                            _showDataControlsSheet(context, ref),
                      ),
                      _MenuItem(
                        icon: Icons.monitor_outlined,
                        label: 'Cloud Browser',
                        onTap: () =>
                            _showComingSoonSheet(context, 'Cloud Browser'),
                      ),
                      _MenuItem(
                        icon: Icons.settings_suggest_outlined,
                        label: 'Skills',
                        onTap: () =>
                            _showEmptySheet(context, 'Skills',
                                'No skills configured yet.'),
                      ),
                      _MenuItem(
                        icon: Icons.cable_outlined,
                        label: 'Connectors',
                        onTap: () => _showConnectorsSheet(context),
                      ),
                      _MenuItem(
                        icon: Icons.integration_instructions_outlined,
                        label: 'Integrations',
                        onTap: () =>
                            _showComingSoonSheet(context, 'Integrations'),
                      ),
                    ])
                        .animate(delay: 180.ms)
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: 0.06, end: 0),
                    const SizedBox(height: 12),
                    _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.help_outline_rounded,
                        label: 'Help & Support',
                        onTap: () => _showHelpSheet(context),
                      ),
                      _MenuItem(
                        icon: Icons.info_outline_rounded,
                        label: 'About',
                        onTap: () => _showAboutSheet(context),
                      ),
                    ])
                        .animate(delay: 220.ms)
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: 0.06, end: 0),
                    const SizedBox(height: 32),
                    Text(
                      'Manus v1.6.0',
                      style: TextStyle(
                          color: cs.secondary, fontSize: 12),
                    ).animate(delay: 260.ms).fadeIn(duration: 300.ms),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _showAppearanceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AppearanceSheet(),
    );
  }

  static void _showDataControlsSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _DataControlsSheet(
        onApiKeyTap: () {
          Navigator.pop(context);
          context.pushNamed(AppRoutes.apikeyName);
        },
      ),
    );
  }

  static void _showKnowledgeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _KnowledgeSheet(),
    );
  }

  static void _showConnectorsSheet(BuildContext context) {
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
      builder: (_) => _ConnectorsSheet(),
    );
  }

  static void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _HelpSheet(),
    );
  }

  static void _showAboutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AboutSheet(),
    );
  }

  static void _showEmptySheet(
      BuildContext context, String title, String message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EmptySheet(title: title, message: message),
    );
  }

  static void _showComingSoonSheet(BuildContext context, String feature) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ComingSoonSheet(feature: feature),
    );
  }
}

// ── App bar ───────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(Icons.arrow_back_ios_rounded,
                    color: cs.onSurface, size: 18),
              ),
            ),
          ),
          Text(
            'manus',
            style: GoogleFonts.playfairDisplay(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
              letterSpacing: 0.5,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(Icons.notifications_outlined,
                      color: cs.onSurface, size: 24),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Avatar ────────────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: const BoxDecoration(
        color: Color(0xFF7B2FBE),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const Text(
        'D',
        style: TextStyle(
            color: Colors.white, fontSize: 36, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── Plan card ─────────────────────────────────────────────────────────────────

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.onUpgrade, required this.onCredits});
  final VoidCallback onUpgrade;
  final VoidCallback onCredits;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Text(
                  'Free',
                  style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onUpgrade,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: cs.onSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Upgrade',
                      style: TextStyle(
                          color: cs.surface,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 0.5, color: cs.outline),
          GestureDetector(
            onTap: onCredits,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Text('✦',
                      style: TextStyle(color: cs.onSurface, fontSize: 16)),
                  const SizedBox(width: 10),
                  Text('Credits',
                      style: TextStyle(color: cs.onSurface, fontSize: 15)),
                  const Spacer(),
                  Text('300',
                      style: TextStyle(color: cs.secondary, fontSize: 15)),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded,
                      color: cs.secondary, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Menu card & item ──────────────────────────────────────────────────────────

class _MenuItem {
  const _MenuItem(
      {required this.icon, required this.label, this.onTap, this.trailingLabel});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? trailingLabel;
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              if (i != 0)
                Container(
                  height: 0.5,
                  color: cs.outline,
                  margin: const EdgeInsets.only(left: 52),
                ),
              GestureDetector(
                onTap: item.onTap,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Icon(item.icon, color: cs.onSurface, size: 20),
                      const SizedBox(width: 14),
                      Text(item.label,
                          style: TextStyle(
                              color: cs.onSurface, fontSize: 15)),
                      const Spacer(),
                      if (item.trailingLabel != null) ...[
                        Text(item.trailingLabel!,
                            style: TextStyle(
                                color: cs.secondary, fontSize: 14)),
                        const SizedBox(width: 6),
                      ],
                      Icon(Icons.chevron_right_rounded,
                          color: cs.secondary, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ── Bottom sheet: Data controls ───────────────────────────────────────────────

class _DataControlsSheet extends StatefulWidget {
  const _DataControlsSheet({this.onApiKeyTap});
  final VoidCallback? onApiKeyTap;

  @override
  State<_DataControlsSheet> createState() => _DataControlsSheetState();
}

class _DataControlsSheetState extends State<_DataControlsSheet> {
  bool _improveToggle = true;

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
            child: Text('Data Controls',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        InkWell(
          onTap: widget.onApiKeyTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                Icon(Icons.key_outlined, color: cs.onSurface, size: 20),
                const SizedBox(width: 14),
                Text('API Key Settings',
                    style: TextStyle(color: cs.onSurface, fontSize: 15)),
                const Spacer(),
                Icon(Icons.chevron_right_rounded,
                    color: cs.secondary, size: 20),
              ],
            ),
          ),
        ),
        Container(
            height: 0.5,
            color: cs.outline,
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_outlined,
                  color: cs.onSurface, size: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Improve Manus',
                        style: TextStyle(
                            color: cs.onSurface, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text('Help improve AI using your conversations',
                        style: TextStyle(
                            color: cs.secondary, fontSize: 12)),
                  ],
                ),
              ),
              Switch(
                value: _improveToggle,
                onChanged: (v) => setState(() => _improveToggle = v),
                activeThumbColor: cs.surface,
                activeTrackColor: cs.onSurface,
                inactiveThumbColor: cs.secondary,
                inactiveTrackColor: cs.surfaceContainerHighest,
              ),
            ],
          ),
        ),
        Container(
            height: 0.5,
            color: cs.outline,
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                Icon(Icons.download_outlined,
                    color: cs.onSurface, size: 20),
                const SizedBox(width: 14),
                Text('Export Conversations',
                    style: TextStyle(color: cs.onSurface, fontSize: 15)),
                const Spacer(),
                Icon(Icons.chevron_right_rounded,
                    color: cs.secondary, size: 20),
              ],
            ),
          ),
        ),
        Container(
            height: 0.5,
            color: cs.outline,
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        InkWell(
          onTap: () => _confirmClear(context),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded,
                    color: Colors.red, size: 20),
                SizedBox(width: 14),
                Text('Clear Conversation History',
                    style: TextStyle(color: Colors.red, fontSize: 15)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  void _confirmClear(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text('Clear History?',
            style: TextStyle(color: cs.onSurface, fontSize: 17)),
        content: Text(
            'This will permanently delete all your conversations. This cannot be undone.',
            style: TextStyle(color: cs.secondary, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: cs.secondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Clear',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// ── Bottom sheet: Knowledge ───────────────────────────────────────────────────

class _KnowledgeSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Knowledge',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
                'Upload documents, notes, or files to give Manus persistent context.',
                style: TextStyle(color: cs.secondary, fontSize: 13)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outline),
            ),
            child: Column(
              children: [
                Icon(Icons.upload_file_outlined,
                    color: cs.secondary, size: 36),
                const SizedBox(height: 10),
                Text('No knowledge files yet',
                    style: TextStyle(color: cs.onSurface, fontSize: 14)),
                const SizedBox(height: 4),
                Text('Tap to add a file',
                    style: TextStyle(color: cs.secondary, fontSize: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

// ── Bottom sheet: Connectors ──────────────────────────────────────────────────

class _ConnectorsSheet extends StatelessWidget {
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
              child: Text('Connectors',
                  style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.w600)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                  'Connect Manus to your tools and services.',
                  style: TextStyle(color: cs.secondary, fontSize: 13)),
            ),
          ),
          ..._connectors.map((c) => _ConnectorRow(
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

class _ConnectorRow extends StatefulWidget {
  const _ConnectorRow(
      {required this.icon,
      required this.name,
      required this.description});
  final IconData icon;
  final String name;
  final String description;

  @override
  State<_ConnectorRow> createState() => _ConnectorRowState();
}

class _ConnectorRowState extends State<_ConnectorRow> {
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
                    ? Theme.of(context).extension<ChatThemeExtension>()!.accentColor.withValues(alpha: 0.15)
                    : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _connected ? 'Connected' : 'Connect',
                style: TextStyle(
                  color: _connected
                      ? Theme.of(context).extension<ChatThemeExtension>()!.accentColor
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

// ── Bottom sheet: Help ────────────────────────────────────────────────────────

class _HelpSheet extends StatelessWidget {
  static const _items = [
    (Icons.article_outlined, 'Documentation', 'Guides and tutorials'),
    (Icons.bug_report_outlined, 'Report a Bug', 'Help us improve Manus'),
    (Icons.forum_outlined, 'Community Forum', 'Ask the community'),
    (Icons.email_outlined, 'Contact Support', 'Get direct help'),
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
            child: Text('Help & Support',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        ..._items.map((item) => InkWell(
              onTap: () => Navigator.pop(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          Icon(item.$1, color: cs.onSurface, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.$2,
                            style: TextStyle(
                                color: cs.onSurface,
                                fontSize: 14,
                                fontWeight: FontWeight.w500)),
                        Text(item.$3,
                            style: TextStyle(
                                color: cs.secondary, fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    Icon(Icons.chevron_right_rounded,
                        color: cs.secondary, size: 20),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 20),
      ],
    );
  }
}

// ── Bottom sheet: About ───────────────────────────────────────────────────────

class _AboutSheet extends StatelessWidget {
  const _AboutSheet();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        const SizedBox(height: 20),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7B2FBE), Color(0xFF4A9EFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: const Text('✦',
              style: TextStyle(color: Colors.white, fontSize: 26)),
        ),
        const SizedBox(height: 14),
        Text('Manus',
            style: TextStyle(
                color: cs.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('Version 1.6.0',
            style: TextStyle(color: cs.secondary, fontSize: 13)),
        const SizedBox(height: 24),
        Container(
            height: 0.5,
            color: cs.outline,
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        InkWell(
          onTap: () => Navigator.pop(context),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.privacy_tip_outlined,
                    color: cs.onSurface, size: 20),
                const SizedBox(width: 14),
                Text('Privacy Policy',
                    style: TextStyle(color: cs.onSurface, fontSize: 15)),
                const Spacer(),
                Icon(Icons.chevron_right_rounded,
                    color: cs.secondary, size: 20),
              ],
            ),
          ),
        ),
        Container(
            height: 0.5,
            color: cs.outline,
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        InkWell(
          onTap: () => Navigator.pop(context),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.description_outlined,
                    color: cs.onSurface, size: 20),
                const SizedBox(width: 14),
                Text('Terms of Service',
                    style: TextStyle(color: cs.onSurface, fontSize: 15)),
                const Spacer(),
                Icon(Icons.chevron_right_rounded,
                    color: cs.secondary, size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

// ── Bottom sheet: Empty state ─────────────────────────────────────────────────

class _EmptySheet extends StatelessWidget {
  const _EmptySheet({required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(title,
                    style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 40),
              Icon(Icons.inbox_outlined,
                  color: cs.secondary, size: 48),
              const SizedBox(height: 14),
              Text(message,
                  style: TextStyle(
                      color: cs.secondary, fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Bottom sheet: Coming soon ─────────────────────────────────────────────────

class _ComingSoonSheet extends StatelessWidget {
  const _ComingSoonSheet({required this.feature});
  final String feature;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(feature,
                    style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 40),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.rocket_launch_outlined,
                    color: cs.secondary, size: 28),
              ),
              const SizedBox(height: 16),
              Text('Coming Soon',
                  style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('$feature is currently in development\nand will be available in a future update.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: cs.secondary,
                      fontSize: 13,
                      height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Bottom sheet: Appearance ──────────────────────────────────────────────────

class _AppearanceSheet extends ConsumerWidget {
  const _AppearanceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeModeProvider);

    return Material(
      color: cs.surfaceContainerHigh,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Appearance',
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
                'Choose how Manus looks on your device.',
                style: TextStyle(color: cs.secondary, fontSize: 13),
              ),
            ),
          ),
          _ThemeOption(
            label: 'System',
            description: 'Follows your device setting',
            icon: Icons.phone_android_rounded,
            isSelected: themeMode == ThemeMode.system,
            onTap: () => ref
                .read(themeModeProvider.notifier)
                .setThemeMode(ThemeMode.system),
          ),
          Container(
              height: 0.5,
              color: cs.outline,
              margin: const EdgeInsets.symmetric(horizontal: 20)),
          _ThemeOption(
            label: 'Light',
            description: 'Always use light appearance',
            icon: Icons.light_mode_outlined,
            isSelected: themeMode == ThemeMode.light,
            onTap: () => ref
                .read(themeModeProvider.notifier)
                .setThemeMode(ThemeMode.light),
          ),
          Container(
              height: 0.5,
              color: cs.outline,
              margin: const EdgeInsets.symmetric(horizontal: 20)),
          _ThemeOption(
            label: 'Dark',
            description: 'Always use dark appearance',
            icon: Icons.dark_mode_outlined,
            isSelected: themeMode == ThemeMode.dark,
            onTap: () => ref
                .read(themeModeProvider.notifier)
                .setThemeMode(ThemeMode.dark),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      splashColor: cs.onSurface.withValues(alpha: 0.04),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? cs.onSurface.withValues(alpha: 0.1)
                    : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isSelected ? cs.onSurface : cs.secondary,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? cs.onSurface : cs.secondary,
                      fontSize: 15,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                        color: cs.secondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: isSelected ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 150),
              child: Icon(Icons.check_rounded,
                  color: cs.onSurface, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared: sheet handle ──────────────────────────────────────────────────────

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
