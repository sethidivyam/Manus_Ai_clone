import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/extensions/context_extensions.dart';

class StreamingCursor extends StatelessWidget {
  const StreamingCursor({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2.5,
      height: 16,
      decoration: BoxDecoration(
        color: context.colorScheme.onSurface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(1.5),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .fadeIn(duration: 400.ms)
        .then()
        .fadeOut(duration: 400.ms);
  }
}

class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (i) => _Dot(delay: Duration(milliseconds: i * 150)),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.delay});
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: context.colorScheme.secondary.withValues(alpha: 0.6),
        shape: BoxShape.circle,
      ),
    )
        .animate(
          delay: delay,
          onPlay: (c) => c.repeat(),
        )
        .scaleXY(
          begin: 0.6,
          end: 1.0,
          duration: 500.ms,
          curve: Curves.easeInOut,
        )
        .then()
        .scaleXY(
          begin: 1.0,
          end: 0.6,
          duration: 500.ms,
          curve: Curves.easeInOut,
        );
  }
}
