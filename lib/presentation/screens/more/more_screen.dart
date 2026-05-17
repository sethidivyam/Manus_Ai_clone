import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../routing/routes.dart';
import '../../providers/settings_provider.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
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
                    const Text(
                      'Divyam Sethi',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700),
                    ).animate(delay: 50.ms).fadeIn(duration: 300.ms),
                    const SizedBox(height: 4),
                    const Text(
                      'divyamsethi18@gmail.com',
                      style:
                          TextStyle(color: Color(0xFF888888), fontSize: 13),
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
                            _showAccountSheet(context, ref),
                      ),
                    ])
                        .animate(delay: 140.ms)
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
                    const Text(
                      'Manus v1.6.0',
                      style: TextStyle(
                          color: Color(0xFF444444), fontSize: 12),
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

  static void _showAccountSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AccountSheet(
        onSignOut: () async {
          Navigator.pop(context);
          await ref.read(onboardingProvider.notifier).signOut();
          if (context.mounted) context.goNamed(AppRoutes.welcomeName);
        },
      ),
    );
  }

  static void _showDataControlsSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _DataControlsSheet(),
    );
  }

  static void _showKnowledgeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _KnowledgeSheet(),
    );
  }

  static void _showConnectorsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ConnectorsSheet(),
    );
  }

  static void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _HelpSheet(),
    );
  }

  static void _showAboutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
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
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EmptySheet(title: title, message: message),
    );
  }

  static void _showComingSoonSheet(BuildContext context, String feature) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.arrow_back_ios_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
          ),
          Text(
            'manus',
            style: GoogleFonts.playfairDisplay(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Stack(
              children: [
                const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.notifications_outlined,
                      color: Colors.white, size: 24),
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
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const Text(
                  'Free',
                  style: TextStyle(
                      color: Colors.white,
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
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Upgrade',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 0.5, color: const Color(0xFF2A2A2A)),
          GestureDetector(
            onTap: onCredits,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
              child: Row(
                children: const [
                  Text('✦',
                      style:
                          TextStyle(color: Colors.white, fontSize: 16)),
                  SizedBox(width: 10),
                  Text('Credits',
                      style: TextStyle(color: Colors.white, fontSize: 15)),
                  Spacer(),
                  Text('300',
                      style: TextStyle(
                          color: Color(0xFF888888), fontSize: 15)),
                  SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF888888), size: 20),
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
      {required this.icon, required this.label, this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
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
                  color: const Color(0xFF2A2A2A),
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
                      Icon(item.icon, color: Colors.white, size: 20),
                      const SizedBox(width: 14),
                      Text(item.label,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 15)),
                      const Spacer(),
                      const Icon(Icons.chevron_right_rounded,
                          color: Color(0xFF666666), size: 20),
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

// ── Bottom sheet: Account ─────────────────────────────────────────────────────

class _AccountSheet extends StatelessWidget {
  const _AccountSheet({required this.onSignOut});
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Account',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        // Avatar + info row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                    color: Color(0xFF7B2FBE), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Text('D',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Divyam Sethi',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  SizedBox(height: 2),
                  Text('divyamsethi18@gmail.com',
                      style: TextStyle(
                          color: Color(0xFF888888), fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
            height: 0.5,
            color: const Color(0xFF2A2A2A),
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        InkWell(
          onTap: () => Navigator.pop(context),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.edit_outlined, color: Colors.white, size: 20),
                SizedBox(width: 14),
                Text('Edit Profile',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                Spacer(),
                Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF666666), size: 20),
              ],
            ),
          ),
        ),
        Container(
            height: 0.5,
            color: const Color(0xFF2A2A2A),
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        InkWell(
          onTap: onSignOut,
          splashColor: Colors.red.withValues(alpha: 0.05),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.logout_rounded, color: Colors.red, size: 20),
                SizedBox(width: 14),
                Text('Sign Out',
                    style: TextStyle(color: Colors.red, fontSize: 15)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

// ── Bottom sheet: Data controls ───────────────────────────────────────────────

class _DataControlsSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Data Controls',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Manage your data stored on this device.',
                style: TextStyle(color: Color(0xFF888888), fontSize: 13)),
          ),
        ),
        InkWell(
          onTap: () => _confirmClear(context),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded,
                    color: Colors.red, size: 20),
                SizedBox(width: 14),
                Text('Clear All Conversations',
                    style: TextStyle(color: Colors.red, fontSize: 15)),
              ],
            ),
          ),
        ),
        Container(
            height: 0.5,
            color: const Color(0xFF2A2A2A),
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        InkWell(
          onTap: () => Navigator.pop(context),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.key_outlined, color: Colors.white, size: 20),
                SizedBox(width: 14),
                Text('API Key Settings',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                Spacer(),
                Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF666666), size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1C),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear All Conversations?',
            style: TextStyle(color: Colors.white, fontSize: 17)),
        content: const Text(
            'This will permanently delete all your conversations. This action cannot be undone.',
            style: TextStyle(color: Color(0xFF888888), fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF888888))),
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Knowledge',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
                'Upload documents, notes, or files to give Manus persistent context.',
                style: TextStyle(color: Color(0xFF888888), fontSize: 13)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF252525),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFF3A3A3A), style: BorderStyle.solid),
            ),
            child: const Column(
              children: [
                Icon(Icons.upload_file_outlined,
                    color: Color(0xFF666666), size: 36),
                SizedBox(height: 10),
                Text('No knowledge files yet',
                    style: TextStyle(color: Colors.white, fontSize: 14)),
                SizedBox(height: 4),
                Text('Tap to add a file',
                    style:
                        TextStyle(color: Color(0xFF666666), fontSize: 12)),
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Connectors',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
                'Connect Manus to your tools and services.',
                style: TextStyle(color: Color(0xFF888888), fontSize: 13)),
          ),
        ),
        ..._connectors.map((c) => _ConnectorRow(
              icon: c.$1,
              name: c.$2,
              description: c.$3,
            )),
        const SizedBox(height: 20),
      ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(widget.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
                Text(widget.description,
                    style: const TextStyle(
                        color: Color(0xFF888888), fontSize: 12)),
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
                    ? const Color(0xFF1A3A5C)
                    : const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _connected ? 'Connected' : 'Connect',
                style: TextStyle(
                  color: _connected
                      ? const Color(0xFF5AA0E8)
                      : Colors.white,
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Help & Support',
                style: TextStyle(
                    color: Colors.white,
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
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          Icon(item.$1, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.$2,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500)),
                        Text(item.$3,
                            style: const TextStyle(
                                color: Color(0xFF888888), fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right_rounded,
                        color: Color(0xFF666666), size: 20),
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
        const Text('Manus',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text('Version 1.6.0',
            style: TextStyle(color: Color(0xFF888888), fontSize: 13)),
        const SizedBox(height: 24),
        Container(
            height: 0.5,
            color: const Color(0xFF2A2A2A),
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        InkWell(
          onTap: () => Navigator.pop(context),
          child: const Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.privacy_tip_outlined,
                    color: Colors.white, size: 20),
                SizedBox(width: 14),
                Text('Privacy Policy',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                Spacer(),
                Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF666666), size: 20),
              ],
            ),
          ),
        ),
        Container(
            height: 0.5,
            color: const Color(0xFF2A2A2A),
            margin: const EdgeInsets.symmetric(horizontal: 20)),
        InkWell(
          onTap: () => Navigator.pop(context),
          child: const Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.description_outlined,
                    color: Colors.white, size: 20),
                SizedBox(width: 14),
                Text('Terms of Service',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                Spacer(),
                Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF666666), size: 20),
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
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 40),
              const Icon(Icons.inbox_outlined,
                  color: Color(0xFF444444), size: 48),
              const SizedBox(height: 14),
              Text(message,
                  style: const TextStyle(
                      color: Color(0xFF666666), fontSize: 14)),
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
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 40),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.rocket_launch_outlined,
                    color: Color(0xFF888888), size: 28),
              ),
              const SizedBox(height: 16),
              const Text('Coming Soon',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('$feature is currently in development\nand will be available in a future update.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 13,
                      height: 1.5)),
            ],
          ),
        ),
      ],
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
        color: const Color(0xFF3A3A3A),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
