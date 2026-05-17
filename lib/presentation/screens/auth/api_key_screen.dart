import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../routing/routes.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/animated_button.dart';

class ApiKeyScreen extends ConsumerStatefulWidget {
  const ApiKeyScreen({super.key});

  @override
  ConsumerState<ApiKeyScreen> createState() => _ApiKeyScreenState();
}

class _ApiKeyScreenState extends ConsumerState<ApiKeyScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _obscure = true;
  bool _hasError = false;
  String _errorText = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _controller.text.trim();
    if (key.isEmpty) {
      setState(() {
        _hasError = true;
        _errorText = 'Please enter your API key.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    await ref.read(apiKeyProvider.notifier).saveKey(key);

    if (mounted) {
      context.goNamed(AppRoutes.homeName);
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text != null) {
      _controller.text = data!.text!.trim();
      setState(() => _hasError = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onTap: context.hideKeyboard,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                Text('Enter your\nAPI Key', style: context.textTheme.displayLarge)
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 12),
                Text(
                  'Get a free key at aistudio.google.com.\nYour key is stored locally and never shared.',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.secondary,
                    height: 1.6,
                  ),
                )
                    .animate(delay: 80.ms)
                    .fadeIn(duration: 350.ms),
                const SizedBox(height: 40),
                _buildApiKeyField()
                    .animate(delay: 150.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                if (_hasError) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorText,
                    style: TextStyle(
                      color: context.colorScheme.error,
                      fontSize: 13,
                    ),
                  ).animate().fadeIn(duration: 200.ms).shakeX(hz: 3),
                ],
                const Spacer(),
                AnimatedButton(
                  onTap: _isLoading ? null : _save,
                  child: Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      color: context.colorScheme.onSurface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: _isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: context.colorScheme.surface,
                            ),
                          )
                        : Text(
                            'Continue',
                            style: TextStyle(
                              color: context.colorScheme.surface,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                )
                    .animate(delay: 250.ms)
                    .fadeIn(duration: 350.ms),
                SizedBox(height: context.bottomPadding + 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildApiKeyField() {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _hasError
              ? context.colorScheme.error
              : context.colorScheme.outline.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: _controller,
              obscureText: _obscure,
              onChanged: (_) => setState(() => _hasError = false),
              style: context.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'AIzaSy...',
                hintStyle: TextStyle(
                  color: context.colorScheme.secondary.withValues(alpha: 0.5),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          IconButton(
            onPressed: _paste,
            icon: Icon(
              Icons.content_paste_rounded,
              size: 18,
              color: context.colorScheme.secondary,
            ),
            tooltip: 'Paste',
          ),
          IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(
              _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: 18,
              color: context.colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
