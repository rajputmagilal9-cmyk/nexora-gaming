import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/neon_button.dart';
import '../../core/widgets/neon_card.dart';
import '../../core/widgets/section_header.dart';
import '../../data/repositories/demo_data.dart';
import '../../services/storage_service.dart';

/// Thumbnail Maker — pick a template, add custom text + colors + background,
/// import an image, preview, and export to the phone gallery.
class ThumbnailMakerScreen extends StatefulWidget {
  const ThumbnailMakerScreen({super.key});

  @override
  State<ThumbnailMakerScreen> createState() => _ThumbnailMakerScreenState();
}

class _ThumbnailMakerScreenState extends State<ThumbnailMakerScreen> {
  final _boundaryKey = GlobalKey();
  final _text = TextEditingController(text: 'INSANE CLUTCH');

  late ThumbnailTemplate _template = DemoData.thumbnailTemplates.first;
  Color _textColor = Colors.white;
  Color _bgColor = const Color(0xFF0A0A14);
  String? _importedImage;
  double _fontSize = 56;
  bool _useGradientBg = true;

  static const _textColors = [
    Colors.white,
    AppColors.cyan,
    AppColors.electricBlue,
    AppColors.neonPurple,
    AppColors.magenta,
    AppColors.warning,
    AppColors.success,
  ];

  static const _bgColors = [
    Color(0xFF0A0A14),
    Color(0xFF120020),
    Color(0xFF001827),
    Color(0xFF1A0014),
    Color(0xFF06121A),
    Color(0xFF180028),
  ];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final path = await context.read<StorageService>().pickAnyImage();
    if (path != null) setState(() => _importedImage = path);
  }

  Future<void> _export() async {
    LoadingOverlay.show(context, message: 'Exporting to gallery…');
    try {
      final boundary = _boundaryKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();
      final ts = DateTime.now().millisecondsSinceEpoch;

      // Scoped-storage safe on Android 10+.
      await Gal.putImageBytes(
        bytes,
        name: 'nexora_thumb_$ts',
        album: 'NEXORA GAMING',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thumbnail saved to your gallery ✓')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Export failed: $e')));
    } finally {
      LoadingOverlay.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thumbnail Maker'),
        actions: [
          IconButton(
            tooltip: 'Export to gallery',
            onPressed: _export,
            icon: const Icon(Icons.download_for_offline_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _preview(),
          const SizedBox(height: 18),
          _templates(),
          const SizedBox(height: 14),
          _textControls(),
          const SizedBox(height: 14),
          _colorControls(),
          const SizedBox(height: 14),
          _backgroundControls(),
          const SizedBox(height: 18),
          NeonButton(
            label: 'Save to gallery',
            icon: Icons.save_alt,
            expanded: true,
            onPressed: _export,
          ),
        ],
      ),
    );
  }

  Widget _preview() {
    return Center(
      child: RepaintBoundary(
        key: _boundaryKey,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            decoration: BoxDecoration(
              gradient: _useGradientBg
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _bgColor,
                        _template.accentColorValue.withValues(alpha: 0.55),
                        _bgColor,
                      ],
                    )
                  : null,
              color: _useGradientBg ? null : _bgColor,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_importedImage != null && File(_importedImage!).existsSync())
                  ClipRect(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: Image.file(File(_importedImage!)),
                    ),
                  )
                else
                  _decorativeShapes(),
                // darken overlay for text legibility
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.55),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  bottom: 18,
                  right: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_text.text.trim().isNotEmpty)
                        Text(
                          _text.text.toUpperCase(),
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w900,
                            fontSize: _fontSize,
                            color: _textColor,
                            letterSpacing: 1.5,
                            height: 0.95,
                            shadows: [
                              Shadow(
                                color: _template.accentColorValue
                                    .withValues(alpha: 0.9),
                                blurRadius: 18,
                              ),
                              const Shadow(
                                color: Colors.black54,
                                blurRadius: 6,
                                offset: Offset(2, 2),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _template.accentColorValue.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'NEXORA GAMING',
                          style: AppTextStyles.label.copyWith(
                            color: Colors.black,
                            fontSize: 12,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _decorativeShapes() {
    return CustomPaint(
      size: Size.infinite,
      painter: _BackdropPainter(_template.accentColorValue),
    );
  }

  Widget _templates() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Templates'),
          const SizedBox(height: 10),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DemoData.thumbnailTemplates.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final t = DemoData.thumbnailTemplates[i];
                final selected = t.id == _template.id;
                return GestureDetector(
                  onTap: () => setState(() {
                    _template = t;
                    _bgColor = _bgColorOf(t);
                  }),
                  child: Container(
                    width: 92,
                    decoration: BoxDecoration(
                      color: _bgColorOf(t),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AppColors.cyan : AppColors.cardBorder,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      t.name,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.label.copyWith(
                        color: t.accentColorValue,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _bgColorOf(ThumbnailTemplate t) => _parseColor(t.bg);

  Widget _textControls() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Text'),
          const SizedBox(height: 10),
          TextField(
            controller: _text,
            style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
            decoration: const InputDecoration(hintText: 'Your headline text'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text('Size', style: AppTextStyles.label.copyWith(color: AppColors.textSecondary)),
              Expanded(
                child: Slider(
                  value: _fontSize,
                  min: 24,
                  max: 96,
                  divisions: 12,
                  activeColor: AppColors.cyan,
                  onChanged: (v) => setState(() => _fontSize = v),
                ),
              ),
              Text('${_fontSize.round()}',
                  style: AppTextStyles.label.copyWith(color: AppColors.cyan)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _colorControls() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Text color'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _textColors.map((c) {
              final selected = c.value == _textColor.value;
              return GestureDetector(
                onTap: () => setState(() => _textColor = c),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? Colors.white : AppColors.cardBorder,
                      width: selected ? 3 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _backgroundControls() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Background'),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('Gradient'),
              Switch(
                value: _useGradientBg,
                activeColor: AppColors.cyan,
                onChanged: (v) => setState(() => _useGradientBg = v),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Import image'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _bgColors.map((c) {
              final selected = c.value == _bgColor.value;
              return GestureDetector(
                onTap: () => setState(() => _bgColor = c),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected ? AppColors.cyan : AppColors.cardBorder,
                      width: selected ? 2 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_importedImage != null) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => setState(() => _importedImage = null),
              icon: const Icon(Icons.close, color: AppColors.danger),
              label: const Text('Remove imported image'),
            ),
          ],
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    final h = hex.replaceFirst('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.accent);
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [accent.withValues(alpha: 0.25), Colors.transparent],
      ).createShader(Offset.zero & size);
    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..lineTo(size.width * 0.4, size.height * 0.3)
      ..lineTo(size.width * 0.75, size.height * 0.55)
      ..lineTo(size.width, size.height * 0.35)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = accent.withValues(alpha: 0.5);
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.28),
      size.height * 0.18,
      ring,
    );
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter old) => old.accent != accent;
}

/// Helper extension to read the accent color from a template.
extension on ThumbnailTemplate {
  Color get accentColorValue =>
      Color(int.parse('FF${accent.replaceFirst('#', '')}', radix: 16));
}
