import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_button.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final List<_OnboardPage> _pages = const [
    _OnboardPage(
      icon: Icons.auto_awesome_rounded,
      iconColor: Color(0xFF6C63FF),
      title: 'AI-Powered\nSegmentation',
      body: 'Google ML Kit precisely separates you from any background — fully offline, no internet needed.',
    ),
    _OnboardPage(
      icon: Icons.palette_rounded,
      iconColor: Color(0xFF00D4FF),
      title: 'Professional\nBackgrounds',
      body: 'Choose from 15 passport-approved colors, smooth gradients, or use your own custom background.',
    ),
    _OnboardPage(
      icon: Icons.credit_card_rounded,
      iconColor: Color(0xFF00C896),
      title: 'Instant ID\nPhotos',
      body: 'Pick from 10 international formats — Passport, Visa, Driver\'s License and more. Print-ready A4 sheets included.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemCount: _pages.length,
                  itemBuilder: (_, i) => _buildPage(_pages[i]),
                ),
              ),
              _buildBottom(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(_OnboardPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon with glow
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.iconColor.withValues(alpha: 0.1),
              border: Border.all(color: page.iconColor.withValues(alpha: 0.3), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: page.iconColor.withValues(alpha: 0.25),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(page.icon, color: page.iconColor, size: 48),
          )
              .animate()
              .fadeIn(duration: 500.ms)
              .scale(begin: const Offset(0.7, 0.7), curve: Curves.elasticOut, duration: 700.ms),

          const SizedBox(height: 40),

          Text(
            page.title,
            style: AppTextStyles.displayMedium,
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms)
              .slideY(begin: 0.3, curve: Curves.easeOut),

          const SizedBox(height: 16),

          Text(
            page.body,
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: 350.ms, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildBottom() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          // Dot indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pages.length, (i) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: i == _page ? 24 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: i == _page
                      ? AppColors.primaryGradient
                      : null,
                  color: i == _page ? null : AppColors.textDisabled,
                ),
              );
            }),
          ),

          const SizedBox(height: 32),

          if (_page < _pages.length - 1)
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Next',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => _controller.nextPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                AppButton(
                  label: 'Skip',
                  variant: AppButtonVariant.ghost,
                  onPressed: _done,
                ),
              ],
            )
          else
            AppButton(
              label: 'Get Started',
              icon: Icons.rocket_launch_rounded,
              width: double.infinity,
              onPressed: _done,
            ),
        ],
      ),
    );
  }
}

class _OnboardPage {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;
  const _OnboardPage({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
  });
}
