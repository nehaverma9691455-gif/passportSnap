import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../onboarding/onboarding_screen.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 3000));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('onboarding_done') ?? false;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => seen ? const HomeScreen() : const OnboardingScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              _buildLogo()
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .scale(begin: const Offset(0.6, 0.6), duration: 700.ms, curve: Curves.elasticOut),

              const SizedBox(height: 28),

              // App name
              ShaderMask(
                shaderCallback: (bounds) =>
                    AppColors.primaryGradient.createShader(bounds),
                child: Text(
                  'passportSnap',
                  style: AppTextStyles.displayMedium.copyWith(color: Colors.white),
                ),
              )
                  .animate()
                  .fadeIn(delay: 500.ms, duration: 500.ms)
                  .slideY(begin: 0.3, duration: 500.ms, curve: Curves.easeOut),

              const SizedBox(height: 10),

              // Tagline
              Text(
                'Offline AI Background Remover',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(delay: 800.ms, duration: 500.ms),

              const SizedBox(height: 60),

              // Loading dots
              _buildDots()
                  .animate()
                  .fadeIn(delay: 1200.ms, duration: 400.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1F3E), Color(0xFF0A0E27)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.4),
            blurRadius: 30,
            spreadRadius: 4,
          ),
          BoxShadow(
            color: AppColors.accentCyan.withValues(alpha: 0.2),
            blurRadius: 50,
            spreadRadius: 8,
          ),
        ],
      ),
      child: const _LogoPainterWidget(),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == 0
                ? AppColors.accent
                : AppColors.textDisabled,
          ),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .fadeIn(delay: Duration(milliseconds: 200 * i), duration: 600.ms)
            .then()
            .fadeOut(duration: 600.ms);
      }),
    );
  }
}

class _LogoPainterWidget extends StatelessWidget {
  const _LogoPainterWidget();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LogoPainter(),
      size: const Size(100, 100),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = const LinearGradient(
      colors: [Color(0xFF6C63FF), Color(0xFF00D4FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final strokePaint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill;

    final double cx = size.width * 0.5;
    final double cy = size.height * 0.54;
    final double bw = size.width * 0.60;
    final double bh = size.height * 0.40;

    // Camera body
    final bodyPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: bw, height: bh),
        const Radius.circular(9),
      ));

    // Camera bump on top
    final bumpW = size.width * 0.22;
    final bumpH = size.height * 0.09;
    final bumpPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - bumpW / 2, cy - bh / 2 - bumpH + 2, bumpW, bumpH + 2),
        const Radius.circular(5),
      ));

    canvas.drawPath(bodyPath, strokePaint);
    canvas.drawPath(bumpPath, strokePaint);

    // Lens circle
    canvas.drawCircle(Offset(cx, cy + size.height * 0.02), size.width * 0.115, strokePaint);

    // Lightning bolt inside camera
    final double bx = cx - size.width * 0.045;
    final double by = cy - size.height * 0.065;
    final boltPath = Path();
    boltPath.moveTo(bx + size.width * 0.065, by);
    boltPath.lineTo(bx - size.width * 0.005, by + size.height * 0.065);
    boltPath.lineTo(bx + size.width * 0.030, by + size.height * 0.065);
    boltPath.lineTo(bx - size.width * 0.015, by + size.height * 0.130);
    boltPath.lineTo(bx + size.width * 0.085, by + size.height * 0.055);
    boltPath.lineTo(bx + size.width * 0.045, by + size.height * 0.055);
    boltPath.close();
    canvas.drawPath(boltPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
