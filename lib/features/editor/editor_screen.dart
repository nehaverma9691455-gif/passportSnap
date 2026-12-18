import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/image_utils.dart';
import '../../models/photo_project.dart';
import '../../shared/widgets/app_button.dart';
import '../format/format_screen.dart';
import 'widgets/checkerboard_painter.dart';
import 'widgets/background_presets.dart';

enum _Tab { solid, gradient }

class EditorScreen extends StatefulWidget {
  final PhotoProject project;
  const EditorScreen({super.key, required this.project});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  _Tab _tab = _Tab.solid;
  int _selectedSolidIndex = 0; // white by default
  int _selectedGradientIndex = 0;
  bool _applying = false;
  Uint8List? _previewBytes;

  @override
  void initState() {
    super.initState();
    // Show current final bytes as initial preview
    _previewBytes = widget.project.finalBytes;
  }

  Future<void> _applyBackground() async {
    if (widget.project.maskedPngBytes == null) return;
    setState(() => _applying = true);

    try {
      Uint8List result;

      if (_tab == _Tab.solid) {
        final color = kPassportBgColors[_selectedSolidIndex];
        if (color.colorArgb == 0x00000000) {
          result = ImageUtils.applyTransparentBackground(widget.project.maskedPngBytes!);
        } else {
          result = await compute(
            ImageUtils.applyColorBackground,
            BgColorParams(
              maskedPngBytes: widget.project.maskedPngBytes!,
              colorArgb: color.colorArgb,
            ),
          );
        }
      } else {
        final grad = kGradientPresets[_selectedGradientIndex];
        result = await compute(
          ImageUtils.applyGradientBackground,
          GradientBgParams(
            maskedPngBytes: widget.project.maskedPngBytes!,
            topArgb: grad.topArgb,
            bottomArgb: grad.bottomArgb,
          ),
        );
      }

      widget.project.finalBytes = result;
      if (mounted) setState(() => _previewBytes = result);
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  void _openColorPicker() {
    Color pickerColor = Color(kPassportBgColors[_selectedSolidIndex].colorArgb);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Pick Color', style: AppTextStyles.titleMedium),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: pickerColor,
            onColorChanged: (c) => pickerColor = c,
            labelTypes: const [],
            pickerAreaHeightPercent: 0.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final argb = pickerColor.toARGB32();
              // Add to end of list effectively by updating project color
              widget.project.solidColorArgb = argb;
              _applyCustomColor(argb);
            },
            child: Text('Apply', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  Future<void> _applyCustomColor(int argb) async {
    if (widget.project.maskedPngBytes == null) return;
    setState(() => _applying = true);
    try {
      final result = await compute(
        ImageUtils.applyColorBackground,
        BgColorParams(maskedPngBytes: widget.project.maskedPngBytes!, colorArgb: argb),
      );
      widget.project.finalBytes = result;
      if (mounted) setState(() => _previewBytes = result);
    } finally {
      if (mounted) setState(() => _applying = false);
    }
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
              Expanded(child: _buildPreview()),
              _buildTabBar(),
              _buildTabContent(),
              _buildNextButton(),
              const SizedBox(height: 16),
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
            child: Text('Edit Background', style: AppTextStyles.titleMedium, textAlign: TextAlign.center),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Checkerboard (visible when transparent)
            if (_tab == _Tab.solid && kPassportBgColors[_selectedSolidIndex].colorArgb == 0x00000000)
              Positioned.fill(
                child: CustomPaint(painter: const CheckerboardPainter()),
              ),

            // Photo preview
            if (_previewBytes != null)
              Center(
                child: InteractiveViewer(
                  child: Image.memory(
                    _previewBytes!,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  ),
                ),
              )
            else
              const Center(child: CircularProgressIndicator()),

            // Applying overlay
            if (_applying)
              Positioned.fill(
                child: Container(
                  color: AppColors.background.withValues(alpha: 0.5),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(AppColors.accent),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: _Tab.values.map((tab) {
            final selected = _tab == tab;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _tab = tab);
                  _applyBackground();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: selected ? AppColors.primaryGradient : null,
                  ),
                  child: Center(
                    child: Text(
                      tab == _Tab.solid ? 'Solid' : 'Gradient',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: selected ? Colors.white : AppColors.textSecondary,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    if (_tab == _Tab.solid) {
      return _buildSolidContent();
    } else {
      return _buildGradientContent();
    }
  }

  Widget _buildSolidContent() {
    return SizedBox(
      height: 130,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                scrollDirection: Axis.horizontal,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: kPassportBgColors.length + 1,
                itemBuilder: (_, i) {
                  if (i == kPassportBgColors.length) {
                    // Custom color picker button
                    return GestureDetector(
                      onTap: _openColorPicker,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: AppColors.primaryGradient,
                        ),
                        child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                      ),
                    );
                  }
                  final color = kPassportBgColors[i];
                  final selected = _selectedSolidIndex == i;
                  final c = Color(color.colorArgb);
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedSolidIndex = i);
                      _applyBackground();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: color.colorArgb == 0x00000000 ? null : c,
                        border: Border.all(
                          color: selected ? AppColors.accent : AppColors.divider,
                          width: selected ? 2.5 : 1,
                        ),
                      ),
                      child: color.colorArgb == 0x00000000
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CustomPaint(
                                painter: const CheckerboardPainter(),
                                child: selected
                                    ? const Icon(Icons.check_rounded, color: AppColors.accent, size: 16)
                                    : null,
                              ),
                            )
                          : selected
                              ? const Icon(Icons.check_rounded, color: AppColors.accent, size: 16)
                              : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradientContent() {
    return SizedBox(
      height: 130,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: 10),
          itemCount: kGradientPresets.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) {
            final grad = kGradientPresets[i];
            final selected = _selectedGradientIndex == i;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedGradientIndex = i);
                _applyBackground();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [Color(grad.topArgb), Color(grad.bottomArgb)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  border: Border.all(
                    color: selected ? AppColors.accent : Colors.transparent,
                    width: 2.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (selected)
                      const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        grad.name,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: AppButton(
        label: 'Choose ID Format',
        icon: Icons.arrow_forward_rounded,
        width: double.infinity,
        isLoading: _applying,
        onPressed: _applying
            ? null
            : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FormatScreen(project: widget.project),
                  ),
                ),
      ),
    );
  }
}
