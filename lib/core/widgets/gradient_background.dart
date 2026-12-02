import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Decorated box providing the subtle neon radial glow + grid backdrop used
/// behind every screen scaffold for a consistent premium look.
class GradientBackground extends StatelessWidget {
  const GradientBackground({
    super.key,
    required this.child,
    this.showGrid = true,
  });

  final Widget child;
  final bool showGrid;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.0, -0.85),
          radius: 1.3,
          colors: [
            Color(0x33A020F0), // purple haze near the top
            AppColors.background,
          ],
          stops: [0.0, 0.55],
        ),
      ),
      child: Stack(
        children: [
          if (showGrid)
            const Positioned.fill(child: _GridBackdrop(opacity: 0.05)),
          child,
        ],
      ),
    );
  }
}

class _GridBackdrop extends StatelessWidget {
  const _GridBackdrop({required this.opacity});
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GridPainter(opacity: opacity),
      size: Size.infinite,
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({required this.opacity});
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final step = 28.0;
    final paint = Paint()
      ..color = AppColors.electricBlue.withValues(alpha: opacity)
      ..strokeWidth = 0.6;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) => old.opacity != opacity;
}
