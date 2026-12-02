import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/neon_button.dart';
import '../../core/widgets/neon_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models/gamer_profile.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import '../settings/settings_screen.dart';
import '../tournament/tournament_screen.dart';

/// Gamer Profile tab.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;
    if (user == null) {
      return const Center(child: Text('Not signed in.'));
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _header(context, user),
          const SizedBox(height: 18),
          _stats(user),
          const SizedBox(height: 18),
          _rankCard(context, user),
          const SizedBox(height: 18),
          _favoriteGames(user),
          const SizedBox(height: 18),
          _social(user),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: NeonButton(
                  label: 'Edit profile',
                  icon: Icons.edit,
                  onPressed: () => _edit(context, user),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen())),
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Settings'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
            ),
            onPressed: () async {
              await auth.signOut();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, GamerProfile user) {
    return NeonCard(
      accent: AppColors.neonPurple,
      glow: true,
      child: Column(
        children: [
          Row(
            children: [
              GamerAvatar(name: user.gamerTag, imageUrl: user.avatarUrl, radius: 38, online: user.isOnline),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(user.gamerTag,
                              style: AppTextStyles.heading.copyWith(fontSize: 22),
                              overflow: TextOverflow.ellipsis),
                        ),
                        if (user.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified, color: AppColors.cyan, size: 18),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(user.displayName,
                        style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        AccentTag(label: user.rank, color: AppColors.cyan, icon: Icons.shield),
                        const SizedBox(width: 6),
                        AccentTag(label: 'Lvl ${user.level}', color: AppColors.neonPurple, icon: Icons.bolt),
                        const SizedBox(width: 6),
                        if (user.isOnline)
                          const AccentTag(label: 'Online', color: AppColors.success, icon: Icons.circle),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (user.bio.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(user.bio,
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 13)),
            ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ((user.xp % 500) / 500).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.surfaceAlt,
              valueColor: const AlwaysStoppedAnimation(AppColors.cyan),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Level ${user.level}',
                  style: AppTextStyles.label.copyWith(color: AppColors.textSecondary, fontSize: 11)),
              Text('${user.xp % 500}/500 XP to next level',
                  style: AppTextStyles.label.copyWith(color: AppColors.textMuted, fontSize: 11)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.05, duration: 320.ms);
  }

  Widget _stats(GamerProfile user) {
    return Row(
      children: [
        StatPill(icon: Icons.groups, value: AppFormatters.compact(user.followers), label: 'Followers', color: AppColors.cyan),
        const SizedBox(width: 10),
        StatPill(icon: Icons.person_add, value: AppFormatters.compact(user.following), label: 'Following', color: AppColors.electricBlue),
        const SizedBox(width: 10),
        StatPill(icon: Icons.emoji_events, value: '${user.tournamentsWon}', label: 'Wins', color: AppColors.neonPurple),
        const SizedBox(width: 10),
        StatPill(icon: Icons.percent, value: '${(user.winRate * 100).round()}%', label: 'Win rate', color: AppColors.success),
      ],
    );
  }

  Widget _rankCard(BuildContext context, GamerProfile user) {
    return NeonCard(
      accent: AppColors.electricBlue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Career'),
          const SizedBox(height: 10),
          Row(
            children: [
              StatPill(icon: Icons.sports_esports, value: '${user.tournamentsPlayed}', label: 'Tournaments'),
              const SizedBox(width: 10),
              StatPill(icon: Icons.emoji_events, value: '${user.tournamentsWon}', label: 'Won'),
              const SizedBox(width: 10),
              StatPill(icon: Icons.timer, value: AppFormatters.compact((user.stats['hoursPlayed'] as num?)?.toInt() ?? 0), label: 'Hours'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const TournamentScreen())),
                  icon: const Icon(Icons.emoji_events_outlined),
                  label: const Text('Find tournaments'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _favoriteGames(GamerProfile user) {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Favourite games'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: user.favoriteGames
                .map((g) => AccentTag(label: g, color: AppColors.neonPurple, icon: Icons.sports_esports))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _social(GamerProfile user) {
    if (user.socialLinks.isEmpty) return const SizedBox.shrink();
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Social'),
          const SizedBox(height: 10),
          Column(
            children: user.socialLinks.entries.map((e) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(_socialIcon(e.key), color: AppColors.cyan),
                title: Text(e.key,
                    style: AppTextStyles.label.copyWith(fontSize: 13)),
                subtitle: Text(e.value,
                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 12)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  IconData _socialIcon(String k) {
    switch (k.toLowerCase()) {
      case 'twitch':
        return Icons.stream;
      case 'youtube':
        return Icons.play_circle_outline;
      case 'twitter':
      case 'x':
        return Icons.alternate_email;
      case 'discord':
        return Icons.forum;
      default:
        return Icons.link;
    }
  }

  void _edit(BuildContext context, GamerProfile user) {
    final tag = TextEditingController(text: user.gamerTag);
    final display = TextEditingController(text: user.displayName);
    final bio = TextEditingController(text: user.bio);
    final country = TextEditingController(text: user.country);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
                Text('Edit profile', style: AppTextStyles.heading.copyWith(fontSize: 18)),
                const SizedBox(height: 12),
                _field(tag, 'Gamer tag'),
                const SizedBox(height: 10),
                _field(display, 'Display name'),
                const SizedBox(height: 10),
                _field(bio, 'Bio', maxLines: 3),
                const SizedBox(height: 10),
                _field(country, 'Country'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        final path = await context.read<StorageService>().pickAvatar();
                        if (path != null) setS(() {});
                      },
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: const Text('Change avatar'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                NeonButton(
                  label: 'Save',
                  icon: Icons.check,
                  expanded: true,
                  onPressed: () async {
                    LoadingOverlay.show(context, message: 'Saving…');
                    try {
                      await context.read<AuthService>().updateProfile(
                            user.copyWith(
                              gamerTag: tag.text.trim(),
                              displayName: display.text.trim(),
                              bio: bio.text.trim(),
                              country: country.text.trim(),
                            ),
                          );
                      if (context.mounted) Navigator.pop(context);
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

  Widget _field(TextEditingController c, String label, {int maxLines = 1}) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(labelText: label),
    );
  }
}
