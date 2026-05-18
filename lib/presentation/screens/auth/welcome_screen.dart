import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../routing/routes.dart';
import '../../providers/settings_provider.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _login(BuildContext context, WidgetRef ref) async {
    await ref.read(onboardingProvider.notifier).complete();
    if (!context.mounted) return;
    final apiKey = ref.read(apiKeyProvider);
    final hasKey = apiKey != null && apiKey.isNotEmpty;
    if (hasKey) {
      context.goNamed(AppRoutes.homeName);
    } else {
      context.goNamed(AppRoutes.apikeyName);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D), // intentionally always dark (brand screen)
      body: Stack(
        children: [
          const _DotBackground(),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                const _HandLogo()
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .scale(
                      begin: const Offset(0.8, 0.8),
                      end: const Offset(1.0, 1.0),
                      curve: Curves.easeOutBack,
                      duration: 600.ms,
                    ),
                const SizedBox(height: 28),
                const Text(
                  'Welcome to Manus',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
                const Spacer(flex: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _SocialButton(
                        icon: _FacebookLogo(),
                        label: 'Continue with Facebook',
                        onTap: () => _login(context, ref),
                      ).animate(delay: 150.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 10),
                      _SocialButton(
                        icon: _GoogleLogo(),
                        label: 'Continue with Google',
                        onTap: () => _login(context, ref),
                      ).animate(delay: 200.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 10),
                      _SocialButton(
                        icon: _MicrosoftLogo(),
                        label: 'Continue with Microsoft',
                        onTap: () => _login(context, ref),
                      ).animate(delay: 250.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 10),
                      _SocialButton(
                        icon: const Icon(Icons.apple, color: Colors.white, size: 22),
                        label: 'Continue with Apple',
                        onTap: () => _login(context, ref),
                      ).animate(delay: 300.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 20),
                      const _OrDivider()
                          .animate(delay: 350.ms)
                          .fadeIn(duration: 300.ms),
                      const SizedBox(height: 20),
                      _SocialButton(
                        icon: const Icon(Icons.mail_outline_rounded, color: Colors.white, size: 20),
                        label: 'Continue with Email',
                        onTap: () => _login(context, ref),
                      ).animate(delay: 400.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        color: Color(0xFF5A5A5A),
                        fontSize: 11.5,
                        height: 1.6,
                      ),
                      children: [
                        TextSpan(text: 'By continuing, you agree to our '),
                        TextSpan(
                          text: 'Terms of Service',
                          style: TextStyle(
                            color: Color(0xFF888888),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        TextSpan(text: ' and\nhave read our '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(
                            color: Color(0xFF888888),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        TextSpan(text: '. © 2026 Meta'),
                      ],
                    ),
                  ),
                ).animate(delay: 450.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DotBackground extends StatelessWidget {
  const _DotBackground();

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(painter: _DotPainter()),
    );
  }
}

class _DotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);
    const dotColors = [
      Color(0x33FF3A3A),
      Color(0x333A6EFF),
      Color(0x22FF3A3A),
      Color(0x223A6EFF),
      Color(0x11FFFFFF),
    ];

    for (int i = 0; i < 220; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.7;
      final radius = rng.nextDouble() * 1.8 + 0.5;
      final color = dotColors[rng.nextInt(dotColors.length)];
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_DotPainter oldDelegate) => false;
}

class _HandLogo extends StatelessWidget {
  const _HandLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: CustomPaint(painter: _HandLogoPainter()),
    );
  }
}

class _HandLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Stylized snapping hand outline
    final path = Path();
    // Thumb
    path.moveTo(w * 0.28, h * 0.58);
    path.quadraticBezierTo(w * 0.18, h * 0.52, w * 0.2, h * 0.42);
    path.quadraticBezierTo(w * 0.22, h * 0.32, w * 0.32, h * 0.34);

    // Index finger
    path.moveTo(w * 0.35, h * 0.52);
    path.lineTo(w * 0.35, h * 0.22);
    path.quadraticBezierTo(w * 0.35, h * 0.14, w * 0.42, h * 0.14);
    path.quadraticBezierTo(w * 0.49, h * 0.14, w * 0.49, h * 0.22);
    path.lineTo(w * 0.49, h * 0.46);

    // Middle finger
    path.moveTo(w * 0.49, h * 0.44);
    path.lineTo(w * 0.49, h * 0.18);
    path.quadraticBezierTo(w * 0.49, h * 0.1, w * 0.56, h * 0.1);
    path.quadraticBezierTo(w * 0.63, h * 0.1, w * 0.63, h * 0.18);
    path.lineTo(w * 0.63, h * 0.44);

    // Ring finger
    path.moveTo(w * 0.63, h * 0.44);
    path.lineTo(w * 0.63, h * 0.22);
    path.quadraticBezierTo(w * 0.63, h * 0.14, w * 0.7, h * 0.14);
    path.quadraticBezierTo(w * 0.77, h * 0.14, w * 0.77, h * 0.22);
    path.lineTo(w * 0.77, h * 0.52);

    // Palm
    path.moveTo(w * 0.35, h * 0.52);
    path.quadraticBezierTo(w * 0.28, h * 0.58, w * 0.28, h * 0.7);
    path.quadraticBezierTo(w * 0.28, h * 0.88, w * 0.5, h * 0.9);
    path.quadraticBezierTo(w * 0.72, h * 0.88, w * 0.77, h * 0.7);
    path.lineTo(w * 0.77, h * 0.52);

    canvas.drawPath(path, p);

    // Snap sparkle lines
    final lp = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(w * 0.82, h * 0.22), Offset(w * 0.92, h * 0.14), lp);
    canvas.drawLine(Offset(w * 0.86, h * 0.36), Offset(w * 0.98, h * 0.34), lp);
    canvas.drawLine(Offset(w * 0.78, h * 0.1), Offset(w * 0.83, h * 0.02), lp);
  }

  @override
  bool shouldRepaint(_HandLogoPainter oldDelegate) => false;
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1C),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2A2A2A), width: 1),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 18,
              top: 0,
              bottom: 0,
              child: Center(child: SizedBox(width: 26, height: 26, child: icon)),
            ),
            Center(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(height: 0.5, color: const Color(0xFF2A2A2A)),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR',
            style: TextStyle(
              color: Color(0xFF666666),
              fontSize: 13,
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
            ),
          ),
        ),
        Expanded(
          child: Container(height: 0.5, color: const Color(0xFF2A2A2A)),
        ),
      ],
    );
  }
}

// ── Brand logos ──────────────────────────────────────────────────────────────

class _FacebookLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: Color(0xFF1877F2),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const Text(
        'f',
        style: TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(painter: _GooglePainter()),
    );
  }
}

class _GooglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.width / 2;
    final r = size.width / 2;

    // Blue arc (top)
    canvas.drawArc(Rect.fromCircle(center: Offset(c, c), radius: r),
        -math.pi * 0.65, math.pi * 0.8, false,
        Paint()..color = const Color(0xFF4285F4)..style = PaintingStyle.stroke..strokeWidth = 3.5..strokeCap = StrokeCap.butt);

    // Red arc (left)
    canvas.drawArc(Rect.fromCircle(center: Offset(c, c), radius: r),
        math.pi * 0.8, math.pi * 0.45, false,
        Paint()..color = const Color(0xFFEA4335)..style = PaintingStyle.stroke..strokeWidth = 3.5..strokeCap = StrokeCap.butt);

    // Yellow arc (bottom)
    canvas.drawArc(Rect.fromCircle(center: Offset(c, c), radius: r),
        math.pi * 1.25, math.pi * 0.35, false,
        Paint()..color = const Color(0xFFFBBC05)..style = PaintingStyle.stroke..strokeWidth = 3.5..strokeCap = StrokeCap.butt);

    // Green arc (right)
    canvas.drawArc(Rect.fromCircle(center: Offset(c, c), radius: r),
        math.pi * 1.6, math.pi * 0.35, false,
        Paint()..color = const Color(0xFF34A853)..style = PaintingStyle.stroke..strokeWidth = 3.5..strokeCap = StrokeCap.butt);

    // Horizontal bar of "G"
    canvas.drawLine(
      Offset(c, c),
      Offset(size.width * 0.92, c),
      Paint()..color = const Color(0xFF4285F4)..strokeWidth = 3.5..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GooglePainter oldDelegate) => false;
}

class _MicrosoftLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(painter: _MsPainter()),
    );
  }
}

class _MsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final half = size.width / 2;
    const gap = 1.5;

    final rects = [
      (Rect.fromLTWH(0, 0, half - gap, half - gap), const Color(0xFFF35325)),
      (Rect.fromLTWH(half + gap, 0, half - gap, half - gap), const Color(0xFF81BC06)),
      (Rect.fromLTWH(0, half + gap, half - gap, half - gap), const Color(0xFF05A6F0)),
      (Rect.fromLTWH(half + gap, half + gap, half - gap, half - gap), const Color(0xFFFFBA08)),
    ];

    for (final (rect, color) in rects) {
      canvas.drawRect(rect, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_MsPainter oldDelegate) => false;
}
