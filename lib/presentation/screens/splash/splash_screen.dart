import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../routing/routes.dart';
import '../../providers/settings_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key, required this.isLoggedIn});
  final bool isLoggedIn;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    if (widget.isLoggedIn) {
      final apiKey = ref.read(apiKeyProvider);
      final hasKey = apiKey != null && apiKey.isNotEmpty;
      if (hasKey) {
        context.goNamed(AppRoutes.homeName);
      } else {
        context.goNamed(AppRoutes.apikeyName);
      }
    } else {
      context.goNamed(AppRoutes.welcomeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ManusHandIcon()
                .animate()
                .scale(
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1.0, 1.0),
                  duration: 600.ms,
                  curve: Curves.easeOutBack,
                )
                .fadeIn(duration: 400.ms),
            const SizedBox(height: 20),
            Text(
              'manus',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                letterSpacing: 1,
                fontFamily: 'serif',
              ),
            )
                .animate(delay: 200.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
          ],
        ),
      ),
    );
  }
}

class _ManusHandIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: CustomPaint(painter: _HandPainter()),
    );
  }
}

class _HandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Palm
    final palm = Path()
      ..moveTo(w * 0.25, h * 0.85)
      ..quadraticBezierTo(w * 0.15, h * 0.9, w * 0.18, h * 0.7)
      ..lineTo(w * 0.18, h * 0.45)
      ..quadraticBezierTo(w * 0.18, h * 0.38, w * 0.25, h * 0.38)
      ..quadraticBezierTo(w * 0.3, h * 0.38, w * 0.32, h * 0.43)
      ..lineTo(w * 0.32, h * 0.28)
      ..quadraticBezierTo(w * 0.32, h * 0.2, w * 0.39, h * 0.2)
      ..quadraticBezierTo(w * 0.46, h * 0.2, w * 0.46, h * 0.28)
      ..lineTo(w * 0.46, h * 0.24)
      ..quadraticBezierTo(w * 0.46, h * 0.16, w * 0.53, h * 0.16)
      ..quadraticBezierTo(w * 0.6, h * 0.16, w * 0.6, h * 0.24)
      ..lineTo(w * 0.6, h * 0.28)
      ..quadraticBezierTo(w * 0.6, h * 0.2, w * 0.67, h * 0.2)
      ..quadraticBezierTo(w * 0.75, h * 0.2, w * 0.75, h * 0.3)
      ..lineTo(w * 0.75, h * 0.55)
      ..quadraticBezierTo(w * 0.82, h * 0.52, w * 0.82, h * 0.6)
      ..quadraticBezierTo(w * 0.82, h * 0.72, w * 0.68, h * 0.78)
      ..lineTo(w * 0.6, h * 0.85)
      ..quadraticBezierTo(w * 0.5, h * 0.92, w * 0.25, h * 0.85)
      ..close();

    canvas.drawPath(palm, paint);

    // Snap indicator lines
    final linePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
        Offset(w * 0.82, h * 0.2), Offset(w * 0.95, h * 0.15), linePaint);
    canvas.drawLine(
        Offset(w * 0.78, h * 0.1), Offset(w * 0.88, h * 0.05), linePaint);
    canvas.drawLine(
        Offset(w * 0.9, h * 0.3), Offset(w * 1.0, h * 0.28), linePaint);
  }

  @override
  bool shouldRepaint(_HandPainter oldDelegate) => false;
}
