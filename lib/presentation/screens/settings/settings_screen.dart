import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/haptic_service.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../providers/chat_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _apiKeyController;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _apiKeyController = TextEditingController(
      text: ref.read(apiKeyProvider) ?? '',
    );
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _saveApiKey() async {
    final key = _apiKeyController.text.trim();
    await ref.read(apiKeyProvider.notifier).saveKey(key);
    if (mounted) context.showSnackBar('API key saved');
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This will delete all conversations and cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Delete',
              style: TextStyle(color: Theme.of(ctx).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repo = ref.read(chatRepositoryProvider);
      final conversations = repo.getAllConversations();
      for (final c in conversations) {
        await repo.deleteConversation(c.id);
      }
      ref.invalidate(conversationListProvider);
      if (mounted) context.showSnackBar('All conversations deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text('Settings'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
              onPressed: () => context.pop(),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _SettingsSection(
                  title: 'Appearance',
                  children: [
                    RadioGroup<ThemeMode>(
                      groupValue: themeMode,
                      onChanged: (v) {
                        if (v == null) return;
                        HapticService.selection();
                        ref.read(themeModeProvider.notifier).setThemeMode(v);
                      },
                      child: Column(
                        children: const [
                          _ThemeTile(label: 'System Default', value: ThemeMode.system),
                          _ThemeTile(label: 'Light', value: ThemeMode.light),
                          _ThemeTile(label: 'Dark', value: ThemeMode.dark),
                        ],
                      ),
                    ),
                  ],
                )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.08, end: 0),
                const SizedBox(height: 16),
                _SettingsSection(
                  title: 'API Key',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Gemini API Key', style: context.textTheme.labelLarge),
                          const SizedBox(height: 4),
                          Text(
                            'Get your free key at aistudio.google.com',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colorScheme.secondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _ApiKeyField(
                            controller: _apiKeyController,
                            obscure: _obscureKey,
                            onToggleObscure: () =>
                                setState(() => _obscureKey = !_obscureKey),
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: _saveApiKey,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: context.colorScheme.onSurface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Save',
                                style: TextStyle(
                                  color: context.colorScheme.surface,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
                    .animate(delay: 80.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.08, end: 0),
                const SizedBox(height: 16),
                _SettingsSection(
                  title: 'Data',
                  children: [
                    ListTile(
                      onTap: _clearAllData,
                      leading: Icon(Icons.delete_outline_rounded,
                          color: context.colorScheme.error),
                      title: Text(
                        'Delete all conversations',
                        style: TextStyle(color: context.colorScheme.error),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded,
                          color: context.colorScheme.error),
                    ),
                  ],
                )
                    .animate(delay: 160.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.08, end: 0),
                const SizedBox(height: 32),
                Center(
                  child: Text(
                    'Manus v1.0.0',
                    style: context.textTheme.bodySmall
                        ?.copyWith(color: context.colorScheme.secondary),
                  ),
                ).animate(delay: 240.ms).fadeIn(),
                SizedBox(height: context.bottomPadding + 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.secondary,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: context.colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.label, required this.value});
  final String label;
  final ThemeMode value;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<ThemeMode>(
      value: value,
      title: Text(label, style: context.textTheme.bodyMedium),
      controlAffinity: ListTileControlAffinity.trailing,
      dense: true,
      activeColor: context.colorScheme.onSurface,
    );
  }
}

class _ApiKeyField extends StatelessWidget {
  const _ApiKeyField({
    required this.controller,
    required this.obscure,
    required this.onToggleObscure,
  });
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggleObscure;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: context.colorScheme.outline.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              decoration: const InputDecoration(
                hintText: 'AIzaSy...',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          IconButton(
            onPressed: onToggleObscure,
            icon: Icon(
              obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: 16,
              color: context.colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
