import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';

class CheckerboardPainter extends CustomPainter {
  const CheckerboardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()..color = const Color(0xFFCCCCCC);
    final paint2 = Paint()..color = const Color(0xFF999999);
    const int tile = AppConstants.checkerTile;

    for (int row = 0; row < (size.height / tile).ceil(); row++) {
      for (int col = 0; col < (size.width / tile).ceil(); col++) {
        canvas.drawRect(
          Rect.fromLTWH(
            col * tile.toDouble(), row * tile.toDouble(),
            tile.toDouble(), tile.toDouble(),
          ),
          (row + col) % 2 == 0 ? paint1 : paint2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
