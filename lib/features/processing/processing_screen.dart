import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/image_utils.dart';
import '../../models/photo_project.dart';
import '../editor/editor_screen.dart';
import 'segmentation_service.dart';

class ProcessingScreen extends StatefulWidget {
  final PhotoProject project;
  const ProcessingScreen({super.key, required this.project});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  String _status = 'Initializing AI...';
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _runPipeline();
  }

  Future<void> _runPipeline() async {
    try {
      _setStatus('Analyzing your photo...');
      final result = await SegmentationService.segment(widget.project.originalBytes);

      _setStatus('Removing background...');
      final maskedBytes = await compute(
        ImageUtils.applySegmentationMask,
        MaskParams(
          originalBytes: widget.project.originalBytes,
          mask: result.mask,
          maskWidth: result.width,
          maskHeight: result.height,
        ),
      );

      widget.project.maskedPngBytes = maskedBytes;

      // Apply default white background for initial preview
      _setStatus('Applying background...');
      final finalBytes = await compute(
        ImageUtils.applyColorBackground,
        BgColorParams(
          maskedPngBytes: maskedBytes,
          colorArgb: 0xFFFFFFFF,
        ),
      );
      widget.project.finalBytes = finalBytes;

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => EditorScreen(project: widget.project),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _setStatus(String s) {
    if (mounted) setState(() => _status = s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Center(
            child: _failed ? _buildError() : _buildProcessing(),
          ),
        ),
      ),
    );
  }

  Widget _buildProcessing() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Pulsing AI rings
        SizedBox(
          width: 160,
          height: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ring 3 (outer)
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accentCyan.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                ),
              )
                  .animate(onPlay: (c) => c.repeat())
                  .scaleXY(end: 1.25, duration: 1600.ms, curve: Curves.easeOut)
                  .fadeOut(duration: 1600.ms),

              // Ring 2 (middle)
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
              )
                  .animate(onPlay: (c) => c.repeat())
                  .scaleXY(end: 1.3, duration: 1600.ms, delay: 300.ms, curve: Curves.easeOut)
                  .fadeOut(duration: 1600.ms, delay: 300.ms),

              // Center icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A1F3E), Color(0xFF0A0E27)],
                  ),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.4),
                      blurRadius: 20,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.accent,
                  size: 32,
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(end: 1.08, duration: 900.ms, curve: Curves.easeInOut),
            ],
          ),
        ),

        const SizedBox(height: 40),

        ShaderMask(
          shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
          child: Text('AI Processing', style: AppTextStyles.displayMedium.copyWith(color: Colors.white)),
        )
            .animate()
            .fadeIn(duration: 500.ms),

        const SizedBox(height: 12),

        Text(_status, style: AppTextStyles.bodyMedium)
            .animate(key: ValueKey(_status))
            .fadeIn(duration: 300.ms)
            .slideY(begin: 0.2),

        const SizedBox(height: 48),

        // Animated step indicators
        _buildSteps(),
      ],
    );
  }

  Widget _buildSteps() {
    final steps = ['Detect subject', 'Remove background', 'Apply finish'];
    return Column(
      children: steps.asMap().entries.map((e) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(
                    AppColors.accent.withValues(alpha: 0.6),
                  ),
                ),
              )
                  .animate(onPlay: (c) => c.repeat())
                  .rotate(duration: Duration(milliseconds: 1200 + e.key * 200)),
              const SizedBox(width: 10),
              Text(e.value, style: AppTextStyles.labelMedium),
            ],
          )
              .animate()
              .fadeIn(delay: Duration(milliseconds: 200 * e.key + 500), duration: 400.ms),
        );
      }).toList(),
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 60),
          const SizedBox(height: 20),
          Text('Processing Failed', style: AppTextStyles.titleLarge),
          const SizedBox(height: 10),
          Text(
            'Could not segment image. Try a photo with a person clearly visible.',
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }
}
