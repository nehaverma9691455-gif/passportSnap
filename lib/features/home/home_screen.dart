import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/permission_utils.dart';
import '../../shared/widgets/app_card.dart';
import '../capture/capture_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 8),
                    _buildHeroCard(context),
                    const SizedBox(height: 28),
                    _buildSectionLabel('Quick Actions'),
                    const SizedBox(height: 14),
                    _buildQuickActions(context),
                    const SizedBox(height: 32),
                    _buildFeatureHighlights(),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      floating: true,
      pinned: false,
      expandedHeight: 70,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        title: Row(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
              child: const Icon(Icons.camera_enhance_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
              child: Text(
                'passportSnap',
                style: AppTextStyles.titleMedium.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return GestureDetector(
      onTap: () => _openCapture(context),
      child: Container(
        height: 170,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF4A3FD4), Color(0xFF0099CC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              right: 20,
              bottom: -40,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'AI-Powered • Offline',
                      style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  Text('Remove Background', style: AppTextStyles.displayMedium),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'Tap to get started',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 500.ms)
          .slideY(begin: 0.2, duration: 500.ms, curve: Curves.easeOut),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(label, style: AppTextStyles.titleMedium)
        .animate()
        .fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      _QuickAction(
        icon: Icons.camera_alt_rounded,
        label: 'Camera',
        color: AppColors.accent,
        onTap: () => _openCapture(context, useCamera: true),
      ),
      _QuickAction(
        icon: Icons.photo_library_rounded,
        label: 'Gallery',
        color: AppColors.accentCyan,
        onTap: () => _openCapture(context, useCamera: false),
      ),
      _QuickAction(
        icon: Icons.credit_card_rounded,
        label: 'Formats',
        color: AppColors.success,
        onTap: () => _showFormatsInfo(context),
      ),
    ];

    return Row(
      children: actions.asMap().entries.map((e) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: e.key == 0 ? 0 : 8,
              right: e.key == actions.length - 1 ? 0 : 8,
            ),
            child: AppCard(
              onTap: e.value.onTap,
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: e.value.color.withValues(alpha: 0.15),
                    ),
                    child: Icon(e.value.icon, color: e.value.color, size: 22),
                  ),
                  const SizedBox(height: 10),
                  Text(e.value.label, style: AppTextStyles.labelMedium),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 100 * e.key + 300), duration: 400.ms)
                .slideY(begin: 0.3, curve: Curves.easeOut),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFeatureHighlights() {
    final features = [
      (Icons.offline_bolt_rounded, AppColors.accent, '100% Offline', 'No internet required ever'),
      (Icons.photo_size_select_large_rounded, AppColors.accentCyan, '10 ID Formats', 'All major countries'),
      (Icons.print_rounded, AppColors.success, 'A4 Print Sheet', '300 DPI print quality'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Features', style: AppTextStyles.titleMedium)
            .animate()
            .fadeIn(delay: 500.ms, duration: 400.ms),
        const SizedBox(height: 14),
        ...features.asMap().entries.map((e) {
          final (icon, color, title, subtitle) = e.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.12),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTextStyles.titleMedium.copyWith(fontSize: 14)),
                        Text(subtitle, style: AppTextStyles.bodyMedium),
                      ],
                    ),
                  ),
                  Icon(Icons.check_circle_rounded,
                      color: color.withValues(alpha: 0.6), size: 18),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 100 * e.key + 600), duration: 400.ms)
                .slideX(begin: 0.1, curve: Curves.easeOut),
          );
        }),
      ],
    );
  }

  Future<void> _openCapture(BuildContext context, {bool? useCamera}) async {
    if (useCamera == null) {
      // Hero card tap — show bottom sheet to choose
      _showSourceSheet(context);
      return;
    }
    if (useCamera) {
      final granted = await PermissionUtils.requestCamera();
      if (!context.mounted) return;
      if (!granted) {
        _showPermissionDenied(context, 'Camera');
        return;
      }
    }
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CaptureScreen(useCamera: useCamera),
      ),
    );
  }

  void _showSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textDisabled,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text('Choose Source', style: AppTextStyles.titleMedium),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _SourceTile(
                    icon: Icons.camera_alt_rounded,
                    label: 'Camera',
                    color: AppColors.accent,
                    onTap: () {
                      Navigator.pop(context);
                      _openCapture(context, useCamera: true);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SourceTile(
                    icon: Icons.photo_library_rounded,
                    label: 'Gallery',
                    color: AppColors.accentCyan,
                    onTap: () {
                      Navigator.pop(context);
                      _openCapture(context, useCamera: false);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showFormatsInfo(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Select a photo first to choose ID format'),
      ),
    );
  }

  void _showPermissionDenied(BuildContext context, String type) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('$type Permission', style: AppTextStyles.titleMedium),
        content: Text(
          '$type access is required. Please enable it in app settings.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              PermissionUtils.openSettings();
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SourceTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.withValues(alpha: 0.1),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(label, style: AppTextStyles.titleMedium),
          ],
        ),
      ),
    );
  }
}
