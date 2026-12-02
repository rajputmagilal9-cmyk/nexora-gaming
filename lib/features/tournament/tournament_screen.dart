import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/neon_button.dart';
import '../../core/widgets/neon_card.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models/tournament.dart';
import '../../data/repositories/demo_data.dart';
import '../../services/firestore_service.dart';

/// Tournament Zone tab.
class TournamentScreen extends StatefulWidget {
  const TournamentScreen({super.key});

  @override
  State<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState extends State<TournamentScreen> {
  late Future<List<Tournament>> _load;
  String _category = 'All';

  @override
  void initState() {
    super.initState();
    _load = context.read<FirestoreService>().getTournaments();
  }

  Future<void> _refresh() async {
    setState(() => _load = context.read<FirestoreService>().getTournaments());
    await _load;
  }

  @override
  Widget build(BuildContext context) {
    final fs = context.watch<FirestoreService>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Tournament Zone'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.cyan,
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _categoryChips(),
            const SizedBox(height: 12),
            FutureBuilder<List<Tournament>>(
              future: _load,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(
                        child: CircularProgressIndicator(color: AppColors.cyan)),
                  );
                }
                if (snap.hasError || snap.data == null) {
                  return const EmptyState(message: 'Could not load tournaments.');
                }
                final all = snap.data!;
                final filtered = _category == 'All'
                    ? all
                    : all.where((t) => t.category == _category).toList();
                if (filtered.isEmpty) {
                  return EmptyState(
                    message: 'No $_category tournaments right now.',
                    actionLabel: 'Reset filter',
                    onAction: () => setState(() => _category = 'All'),
                  );
                }
                return Column(
                  children: [
                    for (final t in filtered) _tournamentCard(t, fs),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChips() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: DemoData.gameCategories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final c = DemoData.gameCategories[i];
          final selected = c == _category;
          return ChoiceChip(
            label: Text(c),
            selected: selected,
            selectedColor: AppColors.neonPurple.withValues(alpha: 0.35),
            labelStyle: AppTextStyles.label.copyWith(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                  color: selected ? AppColors.cyan : AppColors.cardBorder),
            ),
            onSelected: (_) => setState(() => _category = c),
          );
        },
      ),
    );
  }

  Widget _tournamentCard(Tournament t, FirestoreService fs) {
    final statusColor = t.status == TournamentStatus.live
        ? AppColors.success
        : t.status == TournamentStatus.completed
            ? AppColors.textMuted
            : AppColors.cyan;
    final registered = fs.isRegistered(t);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: NeonCard(
        accent: statusColor,
        glow: t.status == TournamentStatus.live,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.sports_esports, color: statusColor, size: 18),
                const SizedBox(width: 8),
                Text(t.game,
                    style: AppTextStyles.label.copyWith(color: AppColors.textSecondary, fontSize: 12)),
                const Spacer(),
                StatusDot(label: t.status.name.toUpperCase(), color: statusColor),
              ],
            ),
            const SizedBox(height: 10),
            Text(t.title, style: AppTextStyles.heading.copyWith(fontSize: 17)),
            const SizedBox(height: 4),
            Text('${t.format} · ${t.region}',
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
            const SizedBox(height: 10),
            if (t.prizePool.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.emoji_events_outlined, size: 16, color: AppColors.electricBlue),
                  const SizedBox(width: 6),
                  Text(t.prizePool,
                      style: AppTextStyles.label.copyWith(color: AppColors.electricBlue, fontSize: 12)),
                ],
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: AppColors.cyan),
                const SizedBox(width: 4),
                Text(t.startsIn,
                    style: AppTextStyles.label.copyWith(color: AppColors.cyan, fontSize: 12)),
                const Spacer(),
                Text('${t.registeredTeams}/${t.maxTeams} teams',
                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: t.fill,
                minHeight: 6,
                backgroundColor: AppColors.surfaceAlt,
                valueColor: AlwaysStoppedAnimation(statusColor),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showDetail(t, fs),
                    icon: const Icon(Icons.list_alt, size: 16),
                    label: const Text('Details'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NeonButton(
                    label: registered ? 'Registered' : 'Register',
                    icon: registered ? Icons.check : Icons.group_add,
                    height: 42,
                    isLoading: false,
                    onPressed: t.status == TournamentStatus.completed || registered
                        ? null
                        : () => _register(t, fs),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.05, duration: 280.ms);
  }

  Future<void> _register(Tournament t, FirestoreService fs) async {
    LoadingOverlay.show(context, message: 'Registering your team…');
    try {
      await fs.registerTeam(t, 'Team ${context.read<FirestoreService>().popularGamers.first.gamerTag}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registered for ${t.title} ✓')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Registration failed: $e')));
    } finally {
      LoadingOverlay.hide();
    }
  }

  void _showDetail(Tournament t, FirestoreService fs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(t.title, style: AppTextStyles.heading.copyWith(fontSize: 18)),
            const SizedBox(height: 6),
            Text('${t.game} · ${t.format} · ${t.region}',
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Text(t.description,
                style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 18),
            const SectionHeaderRow(title: 'Leaderboard'),
            const SizedBox(height: 10),
            if (t.leaderboard.isEmpty)
              const Text('Leaderboard will appear once matches begin.',
                  style: TextStyle(color: AppColors.textMuted))
            else
              _leaderboardTable(t),
            const SizedBox(height: 18),
            const SectionHeaderRow(title: 'Match schedule & results'),
            const SizedBox(height: 10),
            if (t.matches.isEmpty)
              const Text('Schedule will be posted closer to the event.',
                  style: TextStyle(color: AppColors.textMuted))
            else
              ...t.matches.map(_matchRow),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: NeonButton(
                label: fs.isRegistered(t) ? 'Registered' : 'Register team',
                icon: fs.isRegistered(t) ? Icons.check : Icons.group_add,
                expanded: true,
                onPressed: t.status == TournamentStatus.completed || fs.isRegistered(t)
                    ? null
                    : () {
                        Navigator.pop(context);
                        _register(t, fs);
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _leaderboardTable(Tournament t) {
    return NeonCard(
      padding: EdgeInsets.zero,
      child: Table(
        columnWidths: const {
          0: IntrinsicColumnWidth(),
          1: FlexColumnWidth(),
          2: IntrinsicColumnWidth(),
          3: IntrinsicColumnWidth(),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.cardBorder)),
            ),
            children: [
              _th('#'),
              _th('Team'),
              _th('W-L'),
              _th('Pts'),
            ],
          ),
          for (final e in t.leaderboard)
            TableRow(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.cardBorder)),
              ),
              children: [
                _td('${e.rank}', accent: e.rank <= 3 ? AppColors.cyan : null),
                _td(e.teamName),
                _td('${e.wins}-${e.losses}'),
                _td('${e.points}'),
              ],
            ),
        ],
      ),
    );
  }

  Widget _matchRow(TournamentMatch m) {
    final color = m.status == MatchStatus.live
        ? AppColors.success
        : m.status == MatchStatus.completed
            ? AppColors.textMuted
            : AppColors.cyan;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: NeonCard(
        accent: color,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.round, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 11)),
                  const SizedBox(height: 2),
                  Text('${m.teamA}  ${m.scoreText}  ${m.teamB}',
                      style: AppTextStyles.label.copyWith(fontSize: 14)),
                ],
              ),
            ),
            StatusDot(label: m.status.name.toUpperCase(), color: color),
            const SizedBox(width: 8),
            Text(AppFormatters.time(m.scheduledAt),
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _th(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Text(t, style: AppTextStyles.label.copyWith(color: AppColors.textMuted, fontSize: 11)),
      );

  Widget _td(String t, {Color? accent}) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Text(t,
            style: AppTextStyles.body
                .copyWith(color: accent ?? AppColors.textPrimary, fontSize: 13)),
      );
}

/// Tiny inline section header used inside the detail sheet.
class SectionHeaderRow extends StatelessWidget {
  const SectionHeaderRow({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 4, height: 18, margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(gradient: AppColors.purpleCyan, borderRadius: BorderRadius.circular(4)),
          ),
          Text(title, style: AppTextStyles.heading.copyWith(fontSize: 15)),
        ],
      );
}
