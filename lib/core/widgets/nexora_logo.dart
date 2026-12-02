import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A vector NEXORA logo drawn with [CustomPainter] so it can be tinted,
/// scaled and animated anywhere in the app (splash, headers, empty states).
///
/// The mark: a neon hexagon ring (purple→cyan gradient) with a stylised
/// lightning-cut "N" in the centre, plus four corner accent dots.
class NexoraLogo extends StatelessWidget {
  const NexoraLogo({
    super.key,
    this.size = 120,
    this.progress = 1.0,
    this.glow = true,
  });

  /// Square edge length in dp.
  final double size;

  /// Draw progress in `0..1`. <1 reveals the mark progressively (used by the
  /// splash animation). 1.0 = fully drawn.
  final double progress;

  /// Whether to paint the outer glow.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NexoraLogoPainter(progress: progress, glow: glow),
      ),
    );
  }
}

class _NexoraLogoPainter extends CustomPainter {
  _NexoraLogoPainter({required this.progress, required this.glow});

  final double progress;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final p = progress.clamp(0.0, 1.0);

    // ---- background glow disc ----
    if (glow) {
      final disc = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.neonPurple.withValues(alpha: 0.35),
            AppColors.neonPurple.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: size.width * 0.5));
      canvas.drawCircle(Offset(cx, cy), size.width * 0.48, disc);
    }

    // ---- hexagon ring (two passes) ----
    final ringRadius = size.width * 0.40;
    final ringWidth = size.width * 0.028;
    _drawHexRing(canvas, size, cx, cy, ringRadius, ringWidth,
        AppColors.neonPurple, AppColors.cyan, p);
    _drawHexRing(
      canvas,
      size,
      cx,
      cy,
      ringRadius * 0.85,
      ringWidth * 0.45,
      AppColors.electricBlue,
      AppColors.neonPurple,
      p * 1.2,
    );

    // ---- N mark (lightning-cut) ----
    _drawNMark(canvas, size, cx, cy, p);

    // ---- corner accents ----
    if (p > 0.6) {
      final dotPaint = Paint()..color = AppColors.cyan;
      for (final a in const [math.pi / 6, 5 * math.pi / 6, 7 * math.pi / 6, 11 * math.pi / 6]) {
        final x = cx + math.cos(a) * size.width * 0.46;
        final y = cy + math.sin(a) * size.width * 0.46;
        canvas.drawCircle(Offset(x, y), size.width * 0.008, dotPaint);
      }
    }
  }

  void _drawHexRing(
    Canvas canvas,
    Size size,
    double cx,
    double cy,
    double r,
    double strokeWidth,
    Color c0,
    Color c1,
    double progress,
  ) {
    final pts = <Offset>[];
    for (int i = 0; i < 6; i++) {
      final a = math.pi / 6 + i * math.pi / 3;
      pts.add(Offset(cx + r * math.cos(a), cy + r * math.sin(a)));
    }
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        center: Offset(cx, cy),
        colors: [c0, c1, c0],
        startAngle: 0,
        endAngle: math.pi * 2,
        tileMode: TileMode.mirror,
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    // Reveal the ring progressively by drawing only the first `progress`
    // fraction of segments.
    final totalSegments = 6;
    final visible = (progress.clamp(0.0, 1.0) * totalSegments).ceil();
    for (int i = 0; i < visible && i < totalSegments; i++) {
      final t = (progress.clamp(0.0, 1.0) * totalSegments) - i;
      final start = pts[i];
      final end = pts[(i + 1) % totalSegments];
      final drawEnd = Offset(
        start.dx + (end.dx - start.dx) * t.clamp(0.0, 1.0),
        start.dy + (end.dy - start.dy) * t.clamp(0.0, 1.0),
      );
      canvas.drawLine(start, drawEnd, paint);
    }
  }

  void _drawNMark(
    Canvas canvas,
    Size size,
    double cx,
    double cy,
    double progress,
  ) {
    if (progress <= 0.05) return;
    final h = size.height * 0.42 * progress.clamp(0.0, 1.0);
    final w = h * 0.62;
    final left = cx - w / 2;
    final right = cx + w / 2;
    final top = cy - h / 2;
    final bottom = cy + h / 2;

    final path = Path()
      ..moveTo(left, bottom)
      ..lineTo(left, top)
      ..lineTo(right, bottom)
      ..lineTo(right, top);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.05
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.cyan, AppColors.neonPurple],
      ).createShader(Rect.fromLTWH(left, top, w, h));

    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.09
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = AppColors.cyan.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NexoraLogoPainter old) =>
      old.progress != progress || old.glow != glow;
}
