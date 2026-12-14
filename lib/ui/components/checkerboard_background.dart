// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pola kotak-kotak 12dp statis (`#FFFFFF` & `#E2E8F0`) untuk latar gambar
/// transparan, dibungkus `RepaintBoundary` agar tidak memicu repaint ulang.
class CheckerboardBackground extends StatelessWidget {
  final double cellSize;
  final Widget? child;

  const CheckerboardBackground({
    super.key,
    this.cellSize = 12,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _CheckerboardPainter(cellSize: cellSize),
        child: child,
      ),
    );
  }
}

class _CheckerboardPainter extends CustomPainter {
  final double cellSize;

  const _CheckerboardPainter({required this.cellSize});

  @override
  void paint(Canvas canvas, Size size) {
    final lightPaint = Paint()..color = AppColors.checkerLight;
    final darkPaint = Paint()..color = AppColors.checkerDark;

    canvas.drawRect(Offset.zero & size, lightPaint);

    final cols = (size.width / cellSize).ceil();
    final rows = (size.height / cellSize).ceil();

    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        if ((row + col).isOdd) {
          canvas.drawRect(
            Rect.fromLTWH(
              col * cellSize,
              row * cellSize,
              cellSize,
              cellSize,
            ),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CheckerboardPainter oldDelegate) {
    return oldDelegate.cellSize != cellSize;
  }
}
