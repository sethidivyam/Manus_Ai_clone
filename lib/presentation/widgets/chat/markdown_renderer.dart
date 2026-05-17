import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;

import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/haptic_service.dart';
import '../../../theme/theme_extensions.dart';

class MarkdownRenderer extends StatelessWidget {
  const MarkdownRenderer({
    super.key,
    required this.data,
    required this.textColor,
  });

  final String data;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final chatTheme = context.chatTheme;

    return MarkdownBody(
      data: data,
      selectable: true,
      extensionSet: md.ExtensionSet(
        md.ExtensionSet.gitHubFlavored.blockSyntaxes,
        <md.InlineSyntax>[
          md.EmojiSyntax(),
          ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes,
        ],
      ),
      styleSheet: MarkdownStyleSheet(
        p: context.textTheme.bodyMedium?.copyWith(
          color: textColor,
          height: 1.6,
        ),
        h1: context.textTheme.titleLarge?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        h2: context.textTheme.titleMedium?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        h3: context.textTheme.titleSmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
        strong: context.textTheme.bodyMedium?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
        em: context.textTheme.bodyMedium?.copyWith(
          color: textColor,
          fontStyle: FontStyle.italic,
        ),
        code: TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          color: chatTheme.accentColor,
          backgroundColor: chatTheme.codeBackgroundColor,
        ),
        codeblockDecoration: BoxDecoration(
          color: chatTheme.codeBackgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: chatTheme.borderColor.withValues(alpha: 0.5),
          ),
        ),
        codeblockPadding: const EdgeInsets.all(0),
        blockquoteDecoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: chatTheme.accentColor.withValues(alpha: 0.5),
              width: 3,
            ),
          ),
        ),
        blockquotePadding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
        blockquote: context.textTheme.bodyMedium?.copyWith(
          color: textColor.withValues(alpha: 0.7),
          fontStyle: FontStyle.italic,
        ),
        listBullet: context.textTheme.bodyMedium?.copyWith(
          color: textColor,
        ),
        tableHead: context.textTheme.bodySmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
        tableBody: context.textTheme.bodySmall?.copyWith(color: textColor),
        tableBorder: TableBorder.all(
          color: chatTheme.borderColor.withValues(alpha: 0.5),
          width: 0.5,
        ),
        tableHeadAlign: TextAlign.left,
        tableCellsPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 8,
        ),
        horizontalRuleDecoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: chatTheme.borderColor,
              width: 0.5,
            ),
          ),
        ),
      ),
      builders: {
        'code': _CodeBlockBuilder(chatTheme: chatTheme),
      },
    );
  }
}

class _CodeBlockBuilder extends MarkdownElementBuilder {
  _CodeBlockBuilder({required this.chatTheme});
  final ChatThemeExtension chatTheme;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    if (element.tag != 'code') return null;

    final language = element.attributes['class']
            ?.replaceFirst('language-', '')
            .trim() ??
        '';
    final code = element.textContent;

    if (!code.contains('\n')) return null;

    return _CodeBlock(
      code: code,
      language: language,
      chatTheme: chatTheme,
    );
  }
}

class _CodeBlock extends StatefulWidget {
  const _CodeBlock({
    required this.code,
    required this.language,
    required this.chatTheme,
  });

  final String code;
  final String language;
  final ChatThemeExtension chatTheme;

  @override
  State<_CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<_CodeBlock> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    await HapticService.success();
    setState(() => _copied = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: widget.chatTheme.codeBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: widget.chatTheme.borderColor.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CodeBlockHeader(
            language: widget.language,
            copied: _copied,
            onCopy: _copy,
            chatTheme: widget.chatTheme,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: SelectableText(
              widget.code.trimRight(),
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                height: 1.6,
                color: context.colorScheme.onSurface.withValues(alpha: 0.85),
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeBlockHeader extends StatelessWidget {
  const _CodeBlockHeader({
    required this.language,
    required this.copied,
    required this.onCopy,
    required this.chatTheme,
  });

  final String language;
  final bool copied;
  final VoidCallback onCopy;
  final ChatThemeExtension chatTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: chatTheme.borderColor.withValues(alpha: 0.4),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          if (language.isNotEmpty)
            Text(
              language,
              style: context.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: chatTheme.accentColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          const Spacer(),
          GestureDetector(
            onTap: onCopy,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Row(
                key: ValueKey(copied),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    copied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 13,
                    color: copied
                        ? const Color(0xFF22C55E)
                        : context.colorScheme.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    copied ? 'Copied' : 'Copy',
                    style: context.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: copied
                          ? const Color(0xFF22C55E)
                          : context.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
