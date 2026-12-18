import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/image_utils.dart';
import '../../models/photo_project.dart';
import '../../shared/widgets/app_button.dart';
import '../home/home_screen.dart';

class ExportScreen extends StatefulWidget {
  final PhotoProject project;
  const ExportScreen({super.key, required this.project});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  bool _saving = false;
  bool _sharing = false;
  bool _buildingSheet = false;
  bool _savedSuccess = false;

  Future<void> _saveToGallery() async {
    if (widget.project.finalBytes == null) return;
    setState(() => _saving = true);
    try {
      await Gal.requestAccess();
      await Gal.putImageBytes(
        widget.project.finalBytes!,
        album: 'passportSnap',
        name: 'passport_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (mounted) {
        setState(() => _savedSuccess = true);
        _showSnack('Saved to gallery!', AppColors.success);
      }
    } catch (e) {
      if (mounted) _showSnack('Failed to save: $e', AppColors.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _share() async {
    if (widget.project.finalBytes == null) return;
    setState(() => _sharing = true);
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/passportSnap_share.jpg');
      await file.writeAsBytes(widget.project.finalBytes!);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], subject: 'ID Photo from passportSnap'),
      );
    } catch (e) {
      if (mounted) _showSnack('Could not share: $e', AppColors.error);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _savePrintSheet() async {
    if (widget.project.finalBytes == null) return;
    setState(() => _buildingSheet = true);
    try {
      final sheet = await compute(
        ImageUtils.buildPrintSheet,
        widget.project.finalBytes!,
      );
      await Gal.requestAccess();
      await Gal.putImageBytes(
        sheet,
        album: 'passportSnap',
        name: 'print_sheet_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (mounted) _showSnack('Print sheet saved!', AppColors.success);
    } catch (e) {
      if (mounted) _showSnack('Failed: $e', AppColors.error);
    } finally {
      if (mounted) setState(() => _buildingSheet = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _startOver() {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (_) => false,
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
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      _buildPreview(),
                      const SizedBox(height: 28),
                      _buildFormatInfo(),
                      const SizedBox(height: 28),
                      _buildActions(),
                      const SizedBox(height: 20),
                      _buildStartOver(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          ),
          Expanded(
            child: Text('Export', style: AppTextStyles.titleMedium, textAlign: TextAlign.center),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    if (widget.project.finalBytes == null) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.2),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.memory(
          widget.project.finalBytes!,
          height: 260,
          width: double.infinity,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms)
        .scale(begin: const Offset(0.95, 0.95), duration: 500.ms, curve: Curves.easeOut);
  }

  Widget _buildFormatInfo() {
    final fmt = widget.project.selectedFormat;
    if (fmt == null) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(fmt.flag, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fmt.name, style: AppTextStyles.titleMedium),
            Text(fmt.description, style: AppTextStyles.bodyMedium),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
          ),
          child: Text(
            '${fmt.printCount} per A4',
            style: AppTextStyles.labelMedium.copyWith(color: AppColors.success),
          ),
        ),
      ],
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildActions() {
    return Column(
      children: [
        // Save to Gallery
        AppButton(
          label: _savedSuccess ? 'Saved!' : 'Save to Gallery',
          icon: _savedSuccess ? Icons.check_circle_rounded : Icons.save_alt_rounded,
          width: double.infinity,
          isLoading: _saving,
          onPressed: _saving ? null : _saveToGallery,
        )
            .animate()
            .fadeIn(delay: 300.ms, duration: 400.ms)
            .slideY(begin: 0.2),

        const SizedBox(height: 12),

        // Share
        AppButton(
          label: 'Share',
          icon: Icons.share_rounded,
          variant: AppButtonVariant.secondary,
          width: double.infinity,
          isLoading: _sharing,
          onPressed: _sharing ? null : _share,
        )
            .animate()
            .fadeIn(delay: 400.ms, duration: 400.ms)
            .slideY(begin: 0.2),

        const SizedBox(height: 12),

        // Print sheet
        AppButton(
          label: 'Save A4 Print Sheet',
          icon: Icons.print_rounded,
          variant: AppButtonVariant.ghost,
          width: double.infinity,
          isLoading: _buildingSheet,
          onPressed: _buildingSheet ? null : _savePrintSheet,
        )
            .animate()
            .fadeIn(delay: 500.ms, duration: 400.ms)
            .slideY(begin: 0.2),
      ],
    );
  }

  Widget _buildStartOver() {
    return TextButton.icon(
      onPressed: _startOver,
      icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary, size: 18),
      label: Text('Start Over', style: AppTextStyles.bodyMedium),
    )
        .animate()
        .fadeIn(delay: 600.ms, duration: 400.ms);
  }
}
