import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/neon_button.dart';
import '../../core/widgets/neon_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models/challenge.dart';
import '../../services/firestore_service.dart';

/// Daily Gaming Challenges screen.
class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  late Future<List<Challenge>> _load;

  @override
  void initState() {
    super.initState();
    _load = context.read<FirestoreService>().getChallenges();
  }

  Future<void> _refresh() async {
    setState(() => _load = context.read<FirestoreService>().getChallenges());
    await _load;
  }

  @override
  Widget build(BuildContext context) {
    final fs = context.watch<FirestoreService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Challenges'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: FutureBuilder<List<Challenge>>(
        future: _load,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: AppColors.cyan));
          }
          if (snap.hasError || snap.data == null) {
            return const EmptyState(message: 'Could not load challenges.');
          }
          final all = snap.data!;
          final daily = all.where((c) => c.type == ChallengeType.daily).toList();
          final weekly = all.where((c) => c.type == ChallengeType.weekly).toList();
          final special = all.where((c) => c.type == ChallengeType.special).toList();
          final earned = all.fold<int>(0, (s, c) => s + (c.completed ? c.xpReward : 0));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _summary(all.length, all.where((c) => c.completed).length, earned),
              if (daily.isNotEmpty) ...[
                _group('Daily', daily, fs),
                const SizedBox(height: 16),
              ],
              if (weekly.isNotEmpty) ...[
                _group('Weekly', weekly, fs),
                const SizedBox(height: 16),
              ],
              if (special.isNotEmpty) _group('Special', special, fs),
            ],
          );
        },
      ),
    );
  }

  Widget _summary(int total, int done, int earned) {
    return NeonCard(
      accent: AppColors.neonPurple,
      glow: true,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Progress', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text('$done / $total done',
                    style: AppTextStyles.heading.copyWith(fontSize: 22)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    backgroundColor: AppColors.surfaceAlt,
                    valueColor: const AlwaysStoppedAnimation(AppColors.cyan),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('XP earned',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
              Text('+$earned',
                  style: AppTextStyles.display.copyWith(fontSize: 26, color: AppColors.electricBlue)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _group(String title, List<Challenge> list, FirestoreService fs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: '$title challenges'),
        const SizedBox(height: 10),
        for (final c in list) _challenge(c, fs),
      ],
    );
  }

  Widget _challenge(Challenge c, FirestoreService fs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NeonCard(
        accent: c.completed ? AppColors.success : AppColors.neonPurple,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(c.completed ? Icons.check_circle : Icons.bolt,
                    color: c.completed ? AppColors.success : AppColors.cyan),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.title, style: AppTextStyles.heading.copyWith(fontSize: 15)),
                      Text('${c.game} · +${c.xpReward} XP · expires ${c.type.name}',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 11)),
                    ],
                  ),
                ),
                if (c.completed)
                  const AccentTag(label: 'Done', color: AppColors.success),
              ],
            ),
            const SizedBox(height: 10),
            Text(c.description,
                style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: c.progressPct,
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceAlt,
                      valueColor: AlwaysStoppedAnimation(
                          c.completed ? AppColors.success : AppColors.cyan),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${c.progress}/${c.target}',
                    style: AppTextStyles.label.copyWith(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            NeonButton(
              label: c.completed ? 'Completed' : 'Log progress',
              icon: c.completed ? Icons.check : Icons.add_task,
              height: 40,
              expanded: true,
              onPressed: c.completed
                  ? null
                  : () async {
                      await fs.bumpChallenge(c);
                      _refresh();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Progress logged +1')));
                    },
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.03, duration: 220.ms);
  }
}
