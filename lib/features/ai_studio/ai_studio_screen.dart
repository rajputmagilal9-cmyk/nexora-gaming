import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/neon_button.dart';
import '../../core/widgets/neon_card.dart';
import '../../core/widgets/section_header.dart';
import '../../services/ai_service.dart';
import '../thumbnail_maker/thumbnail_maker_screen.dart';

/// AI Creator Studio tab — five functional content generators.
///
/// Works fully offline via [AiService]'s local generators. The real LLM
/// endpoint is a placeholder until your proxy is configured
/// (see BACKEND_TODO.md).
class AiStudioScreen extends StatefulWidget {
  const AiStudioScreen({super.key});

  @override
  State<AiStudioScreen> createState() => _AiStudioScreenState();
}

class _AiStudioScreenState extends State<AiStudioScreen> {
  final _game = TextEditingController(text: 'Valorant');
  final _topic = TextEditingController(text: 'ranked clutch');
  List<String> _titles = [];
  String _description = '';
  List<String> _hashtags = [];
  List<String> _ideas = [];
  List<String> _thumbText = [];

  @override
  void dispose() {
    _game.dispose();
    _topic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ai = context.read<AiService>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('AI Creator Studio')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _statusBanner(ai),
          const SizedBox(height: 14),
          _inputs(),
          const SizedBox(height: 18),
          _tool(
            title: 'YouTube titles',
            icon: Icons.title,
            results: _titles,
            onGenerate: () async => _titles = await ai.generateTitles(
                game: _game.text, topic: _topic.text),
          ),
          _tool(
            title: 'Video description',
            icon: Icons.description_outlined,
            single: _description,
            onGenerate: () async => _description = await ai.generateDescription(
                game: _game.text, topic: _topic.text),
          ),
          _tool(
            title: 'Hashtags',
            icon: Icons.tag,
            results: _hashtags,
            chips: true,
            onGenerate: () async => _hashtags = await ai.generateHashtags(
                game: _game.text, topic: _topic.text),
          ),
          _tool(
            title: 'Video ideas',
            icon: Icons.lightbulb_outline,
            results: _ideas,
            onGenerate: () async => _ideas = await ai.generateVideoIdeas(
                game: _game.text),
          ),
          _tool(
            title: 'Thumbnail text',
            icon: Icons.text_fields,
            results: _thumbText,
            onGenerate: () async => _thumbText = await ai.generateThumbnailText(
                game: _game.text, topic: _topic.text),
          ),
          const SizedBox(height: 18),
          NeonButton(
            label: 'Open Thumbnail Maker',
            icon: Icons.image,
            expanded: true,
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ThumbnailMakerScreen())),
          ),
        ],
      ),
    );
  }

  Widget _statusBanner(AiService ai) {
    final live = !ai.isLiveBackend;
    return NeonCard(
      accent: live ? AppColors.success : AppColors.warning,
      child: Row(
        children: [
          Icon(live ? Icons.bolt : Icons.cloud_off,
              color: live ? AppColors.success : AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(live ? 'Local generator active' : 'Backend not configured',
                    style: AppTextStyles.heading.copyWith(fontSize: 14)),
                Text(
                  live
                      ? 'Producing real content offline. Connect an LLM proxy for richer output.'
                      : 'Set AI_ENDPOINT in BACKEND_TODO.md to enable live generation.',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputs() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Inputs'),
          const SizedBox(height: 10),
          TextField(
            controller: _game,
            style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Game',
              prefixIcon: Icon(Icons.sports_esports, color: AppColors.cyan, size: 20),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _topic,
            style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Topic / moment',
              prefixIcon: Icon(Icons.flash_on, color: AppColors.cyan, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tool({
    required String title,
    required IconData icon,
    List<String> results = const [],
    String single = '',
    bool chips = false,
    required Future<void> Function() onGenerate,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: NeonCard(
        accent: AppColors.electricBlue,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.cyan, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title, style: AppTextStyles.heading.copyWith(fontSize: 15)),
                ),
                NeonButton(
                  label: 'Generate',
                  icon: Icons.auto_awesome,
                  height: 38,
                  onPressed: () async {
                    LoadingOverlay.show(context, message: 'Generating…');
                    try {
                      await onGenerate();
                    } finally {
                      LoadingOverlay.hide();
                    }
                    setState(() {});
                  },
                ),
              ],
            ),
            if (results.isNotEmpty || single.isNotEmpty) ...[
              const SizedBox(height: 12),
              if (single.isNotEmpty)
                _resultBlock(single)
              else if (chips)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: results
                      .map((t) => ActionChip(
                            label: Text('#$t'),
                            labelStyle: AppTextStyles.label.copyWith(color: AppColors.cyan, fontSize: 12),
                            backgroundColor: AppColors.surfaceAlt,
                            side: const BorderSide(color: AppColors.cardBorder),
                            onPressed: () => _copy('#$t'),
                          ))
                      .toList(),
                )
              else
                Column(
                  children: results.map(_resultRow).toList(),
                ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.04, duration: 240.ms);
  }

  Widget _resultRow(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(10),
                border: const Border(left: BorderSide(color: AppColors.cyan, width: 2)),
              ),
              child: Text(t, style: AppTextStyles.body.copyWith(fontSize: 13)),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.copy, color: AppColors.textMuted, size: 18),
            onPressed: () => _copy(t),
          ),
        ],
      ),
    );
  }

  Widget _resultBlock(String t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border: const Border(left: BorderSide(color: AppColors.cyan, width: 2)),
      ),
      child: Text(t, style: AppTextStyles.body.copyWith(fontSize: 13)),
    );
  }

  void _copy(String t) {
    Clipboard.setData(ClipboardData(text: t));
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied: ${t.length > 40 ? '${t.substring(0, 40)}…' : t}')));
  }
}
