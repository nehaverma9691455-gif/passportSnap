import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/image_utils.dart';
import '../../models/id_format.dart';
import '../../models/photo_project.dart';
import '../../shared/widgets/app_button.dart';
import '../export/export_screen.dart';

class FormatScreen extends StatefulWidget {
  final PhotoProject project;
  const FormatScreen({super.key, required this.project});

  @override
  State<FormatScreen> createState() => _FormatScreenState();
}

class _FormatScreenState extends State<FormatScreen> {
  int _selected = 0;
  bool _applying = false;
  Uint8List? _previewBytes;

  @override
  void initState() {
    super.initState();
    _previewBytes = widget.project.finalBytes;
    widget.project.selectedFormat = kIdFormats[0];
  }

  Future<void> _applyFormat(int index) async {
    if (widget.project.finalBytes == null) return;
    setState(() {
      _selected = index;
      _applying = true;
    });

    final format = kIdFormats[index];
    widget.project.selectedFormat = format;

    try {
      final cropped = await compute(
        ImageUtils.cropToIdFormat,
        CropParams(
          bytes: widget.project.finalBytes!,
          widthMm: format.widthMm,
          heightMm: format.heightMm,
        ),
      );
      widget.project.finalBytes = cropped;
      if (mounted) setState(() => _previewBytes = cropped);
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
              _buildFormatList(),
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
            child: Text('ID Format', style: AppTextStyles.titleMedium, textAlign: TextAlign.center),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    if (_previewBytes == null) return const SizedBox.shrink();

    final format = kIdFormats[_selected];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // White border (passport style)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(10),
              child: AspectRatio(
                aspectRatio: format.aspectRatio,
                child: _applying
                    ? Container(
                        color: AppColors.surface,
                        child: const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation(AppColors.accent),
                          ),
                        ),
                      )
                    : Image.memory(
                        _previewBytes!,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 400.ms),
    );
  }

  Widget _buildFormatList() {
    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        itemCount: kIdFormats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final fmt = kIdFormats[i];
          final selected = _selected == i;
          return GestureDetector(
            onTap: () => _applyFormat(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 80,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: selected
                    ? AppColors.accent.withValues(alpha: 0.15)
                    : AppColors.surface,
                border: Border.all(
                  color: selected ? AppColors.accent : AppColors.divider,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(fmt.flag, style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 4),
                  Text(
                    fmt.name,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: selected ? AppColors.accent : AppColors.textSecondary,
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    fmt.description,
                    style: AppTextStyles.labelMedium.copyWith(fontSize: 9),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 60 * i), duration: 300.ms),
          );
        },
      ),
    );
  }

  Widget _buildNextButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: AppButton(
        label: 'Export Photo',
        icon: Icons.download_rounded,
        width: double.infinity,
        isLoading: _applying,
        onPressed: _applying
            ? null
            : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExportScreen(project: widget.project),
                  ),
                ),
      ),
    );
  }
}
