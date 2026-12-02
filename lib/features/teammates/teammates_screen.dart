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
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models/teammate.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

/// Find Teammates screen — LFG listings + a posting composer.
class TeammatesScreen extends StatefulWidget {
  const TeammatesScreen({super.key});

  @override
  State<TeammatesScreen> createState() => _TeammatesScreenState();
}

class _TeammatesScreenState extends State<TeammatesScreen> {
  late Future<List<TeammateListing>> _load;
  String? _filterGame;

  @override
  void initState() {
    super.initState();
    _load = context.read<FirestoreService>().getTeammates();
  }

  Future<void> _refresh() async {
    setState(() => _load = context.read<FirestoreService>().getTeammates());
    await _load;
  }

  @override
  Widget build(BuildContext context) {
    final fs = context.watch<FirestoreService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Teammates'),
        actions: [
          IconButton(
            tooltip: 'Post an LFG',
            onPressed: () => _postLfg(),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.cyan,
        onRefresh: _refresh,
        child: FutureBuilder<List<TeammateListing>>(
          future: _load,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator(color: AppColors.cyan));
            }
            if (snap.hasError || snap.data == null) {
              return const EmptyState(message: 'Could not load listings.');
            }
            var list = snap.data!;
            if (_filterGame != null) {
              list = list.where((l) => l.game == _filterGame).toList();
            }
            if (list.isEmpty) {
              return const EmptyState(
                  message: 'No teammates looking right now. Post your own LFG!');
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _filters(fs),
                const SizedBox(height: 12),
                for (final l in list) _listing(l, fs),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _filters(FirestoreService fs) {
    final games = <String>{'All'};
    for (final l in fs.popularGamers) {
      games.addAll(l.favoriteGames);
    }
    games.addAll(['Valorant', 'Apex Legends', 'League of Legends', 'Call of Duty: Warzone']);
    final items = games.toList();
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final g = items[i];
          final selected = (_filterGame ?? 'All') == g;
          return ChoiceChip(
            label: Text(g),
            selected: selected,
            selectedColor: AppColors.neonPurple.withValues(alpha: 0.35),
            labelStyle: AppTextStyles.label.copyWith(
                color: selected ? Colors.white : AppColors.textSecondary, fontSize: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: selected ? AppColors.cyan : AppColors.cardBorder)),
            onSelected: (_) => setState(() => _filterGame = g == 'All' ? null : g),
          );
        },
      ),
    );
  }

  Widget _listing(TeammateListing l, FirestoreService fs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NeonCard(
        accent: l.isFull ? AppColors.textMuted : AppColors.electricBlue,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GamerAvatar(name: l.gamer.gamerTag, imageUrl: l.gamer.avatarUrl, radius: 22, online: l.gamer.isOnline),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(l.gamer.gamerTag,
                              style: AppTextStyles.label.copyWith(fontSize: 14)),
                          if (l.gamer.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified, size: 13, color: AppColors.cyan),
                          ],
                        ],
                      ),
                      Text('${l.gamer.rank} · ${AppFormatters.relative(l.postedAt)}',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 11)),
                    ],
                  ),
                ),
                AccentTag(label: l.skillTier, color: AppColors.neonPurple),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                AccentTag(label: l.game, color: AppColors.cyan, icon: Icons.sports_esports),
                const SizedBox(width: 6),
                AccentTag(label: l.role, color: AppColors.electricBlue, icon: Icons.badge),
                const SizedBox(width: 6),
                AccentTag(label: l.region, color: AppColors.textSecondary, icon: Icons.public),
                if (l.micRequired) ...[
                  const SizedBox(width: 6),
                  const AccentTag(label: 'Mic', color: AppColors.success, icon: Icons.mic),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(l.message, style: AppTextStyles.body.copyWith(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('${l.filled}/${l.lookingFor} filled',
                    style: AppTextStyles.label.copyWith(color: AppColors.textMuted, fontSize: 12)),
                const Spacer(),
                NeonButton(
                  label: l.isFull ? 'Full' : 'Apply',
                  icon: l.isFull ? Icons.lock : Icons.send,
                  height: 38,
                  onPressed: l.isFull
                      ? null
                      : () async {
                          await fs.joinListing(l);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Joined ${l.gamer.gamerTag}\'s lobby')));
                          _refresh();
                        },
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.04, duration: 240.ms);
  }

  void _postLfg() {
    final game = TextEditingController(text: 'Valorant');
    final role = TextEditingController(text: 'Duo');
    final message = TextEditingController(text: 'Ranked grind, mic on, no tilt.');
    final region = TextEditingController(text: 'Global');
    bool mic = true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (context, setS) {
          return Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4, margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(color: AppColors.cardBorder, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SectionHeader(title: 'Post an LFG'),
                const SizedBox(height: 12),
                TextField(
                    controller: game,
                    decoration: const InputDecoration(labelText: 'Game'),
                    style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                TextField(
                    controller: role,
                    decoration: const InputDecoration(labelText: 'Role / spot'),
                    style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                TextField(
                    controller: message,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Message'),
                    style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                TextField(
                    controller: region,
                    decoration: const InputDecoration(labelText: 'Region'),
                    style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                SwitchListTile(
                  value: mic,
                  activeColor: AppColors.cyan,
                  title: const Text('Mic required'),
                  onChanged: (v) => setS(() => mic = v),
                ),
                const SizedBox(height: 10),
                NeonButton(
                  label: 'Post listing',
                  icon: Icons.send,
                  expanded: true,
                  onPressed: () async {
                    final user = context.read<AuthService>().currentUser!;
                    LoadingOverlay.show(context, message: 'Posting…');
                    try {
                      await context.read<FirestoreService>().createTeammateListing(
                            gamer: user,
                            game: game.text.trim(),
                            role: role.text.trim(),
                            message: message.text.trim(),
                            region: region.text.trim(),
                            skillTier: user.rank,
                            lookingFor: 1,
                            micRequired: mic,
                          );
                      if (context.mounted) Navigator.pop(context);
                      _refresh();
                    } finally {
                      LoadingOverlay.hide();
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
