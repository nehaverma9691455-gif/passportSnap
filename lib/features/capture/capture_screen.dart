import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/image_utils.dart';
import '../../models/photo_project.dart';
import '../processing/processing_screen.dart';

class CaptureScreen extends StatefulWidget {
  final bool useCamera;
  const CaptureScreen({super.key, required this.useCamera});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  @override
  void initState() {
    super.initState();
    // Auto-trigger picker on first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _pickImage());
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: widget.useCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 90,
    );

    if (file == null) {
      if (mounted) Navigator.pop(context);
      return;
    }

    final bytes = await file.readAsBytes();
    // Downscale to max 1024px for ML Kit input (faster + still great quality)
    final scaled = ImageUtils.downscaleIfNeeded(bytes);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ProcessingScreen(
          project: PhotoProject(originalBytes: scaled),
        ),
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
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                  backgroundColor: AppColors.accent.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.useCamera ? 'Opening camera...' : 'Opening gallery...',
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
