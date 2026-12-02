import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/neon_button.dart';
import '../../core/widgets/neon_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models/challenge.dart';
import '../../data/models/community_post.dart';
import '../../data/models/gamer_profile.dart';
import '../../data/models/news_article.dart';
import '../../data/models/tournament.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../ai_studio/ai_studio_screen.dart';
import '../challenges/challenges_screen.dart';
import '../community/community_screen.dart';
import '../notifications/notifications_screen.dart';
import '../tournament/tournament_screen.dart';

/// Home dashboard — the landing tab after sign-in.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<dynamic>> _load;

  @override
  void initState() {
    super.initState();
    _load = _bootstrap();
  }

  Future<List<dynamic>> _bootstrap() async {
    final fs = context.read<FirestoreService>();
    return Future.wait([
      fs.getTournaments(),
      fs.getPosts(),
      fs.getChallenges(),
    ]);
  }

  Future<void> _refresh() async {
    setState(() => _load = _bootstrap());
    await _load;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final fs = context.watch<FirestoreService>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        color: AppColors.cyan,
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: false,
              expandedHeight: 0,
              automaticallyImplyLeading: false,
              title: Row(
                children: [
                  Text('NEXORA', style: AppTextStyles.display.copyWith(fontSize: 20)),
                  ShaderMask(
                    shaderCallback: (b) =>
                        AppColors.purpleCyan.createShader(b),
                    child: Text(' GAMING',
                        style: AppTextStyles.display
                            .copyWith(fontSize: 20, color: Colors.white)),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                  icon: Stack(
                    children: [
                      const Icon(Icons.notifications_outlined),
                      if (fs.unreadCount > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                                minWidth: 16, minHeight: 16),
                            child: Text(
                              '${fs.unreadCount}',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 9),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
            if (user == null)
              const SliverFillRemaining(
                child: EmptyState(message: 'Sign in to load your dashboard.'),
              )
            else ...[
              SliverToBoxAdapter(child: _welcome(user)),
              SliverToBoxAdapter(
                child: FutureBuilder<List<dynamic>>(
                  future: _load,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.cyan,
                          ),
                        ),
                      );
                    }
                    if (snap.hasError) {
                      return EmptyState(
                        message: 'Could not load feed. Pull to retry.',
                        actionLabel: 'Retry',
                        onAction: _refresh,
                      );
                    }
                    final tournaments = snap.data![0] as List<Tournament>;
                    final posts = snap.data![1] as List<CommunityPost>;
                    final challenges = snap.data![2] as List<Challenge>;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _aiShortcut(),
                        _featuredTournaments(tournaments),
                        _dailyChallenges(challenges),
                        _news(fs.news),
                        _popularGamers(fs.popularGamers),
                        _trendingPosts(posts),
                        const SizedBox(height: 28),
                      ],
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _welcome(GamerProfile user) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: NeonCard(
        accent: AppColors.neonPurple,
        glow: true,
        child: Row(
          children: [
            GamerAvatar(name: user.displayName, imageUrl: user.avatarUrl, radius: 28, online: user.isOnline),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome back,',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary)),
                  Text(user.gamerTag,
                      style: AppTextStyles.heading.copyWith(fontSize: 20)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      AccentTag(label: user.rank, color: AppColors.cyan, icon: Icons.shield),
                      const SizedBox(width: 6),
                      AccentTag(label: 'Lvl ${user.level}', color: AppColors.neonPurple, icon: Icons.bolt),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1, duration: 320.ms);
  }

  Widget _aiShortcut() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: NeonCard(
        accent: AppColors.electricBlue,
        glow: true,
        child: Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.cyan, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AI Creator Studio',
                      style: AppTextStyles.heading.copyWith(fontSize: 16)),
                  Text('Titles · descriptions · hashtags · thumbnails',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            NeonButton(
              label: 'Open',
              icon: Icons.arrow_forward,
              height: 40,
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const AiStudioScreen())),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 80.ms);
  }

  Widget _featuredTournaments(List<Tournament> tournaments) {
    final featured = tournaments.where((t) => t.status != TournamentStatus.completed).take(6).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Featured tournaments',
            actionLabel: 'See all',
            onAction: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const TournamentScreen())),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 168,
            child: featured.isEmpty
                ? const EmptyState(message: 'No featured tournaments right now.')
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 16),
                    itemCount: featured.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => _tournamentCard(featured[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tournamentCard(Tournament t) {
    final statusColor = t.status == TournamentStatus.live
        ? AppColors.success
        : t.status == TournamentStatus.completed
            ? AppColors.textMuted
            : AppColors.cyan;
    return Container(
      width: 248,
      child: NeonCard(
        accent: statusColor,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TournamentScreen())),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.sports_esports, color: statusColor, size: 18),
                const SizedBox(width: 6),
                Text(t.game,
                    style: AppTextStyles.label.copyWith(color: AppColors.textSecondary, fontSize: 12)),
                const Spacer(),
                StatusDot(
                  label: t.status.name.toUpperCase(),
                  color: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.heading.copyWith(fontSize: 15)),
            const SizedBox(height: 6),
            Text(t.format,
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
            const Spacer(),
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: AppColors.cyan),
                const SizedBox(width: 4),
                Text(t.startsIn,
                    style: AppTextStyles.label.copyWith(color: AppColors.cyan, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _dailyChallenges(List<Challenge> challenges) {
    final daily = challenges.where((c) => c.type == ChallengeType.daily).take(3).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Daily challenges',
            actionLabel: 'See all',
            onAction: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ChallengesScreen())),
          ),
          const SizedBox(height: 12),
          Column(
            children: daily.map((c) => _challengeRow(c)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _challengeRow(Challenge c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NeonCard(
        accent: c.completed ? AppColors.success : AppColors.neonPurple,
        child: Row(
          children: [
            Icon(Icons.bolt, color: c.completed ? AppColors.success : AppColors.cyan),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title, style: AppTextStyles.label.copyWith(fontSize: 14)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: c.progressPct,
                      minHeight: 6,
                      backgroundColor: AppColors.surfaceAlt,
                      valueColor: AlwaysStoppedAnimation(
                          c.completed ? AppColors.success : AppColors.cyan),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text('+${c.xpReward} XP',
                style: AppTextStyles.label.copyWith(color: AppColors.electricBlue, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _news(List<NewsArticle> news) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Gaming news'),
          const SizedBox(height: 12),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 16),
              itemCount: news.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _newsCard(news[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _newsCard(NewsArticle n) {
    return Container(
      width: 280,
      child: NeonCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AccentTag(label: n.category, color: AppColors.electricBlue),
            const SizedBox(height: 8),
            Text(n.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.heading.copyWith(fontSize: 14)),
            const Spacer(),
            Text('${n.source} · ${n.readTimeMin} min',
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _popularGamers(List<GamerProfile> gamers) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Popular gamers'),
          const SizedBox(height: 12),
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 16),
              itemCount: gamers.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, i) => _gamerChip(gamers[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gamerChip(GamerProfile g) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          GamerAvatar(name: g.gamerTag, radius: 26, online: g.isOnline),
          const SizedBox(height: 6),
          Text(g.gamerTag,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label.copyWith(fontSize: 12)),
          Text(AppFormatters.compact(g.followers) + ' fans',
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _trendingPosts(List<CommunityPost> posts) {
    final trending = posts.take(3).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Trending in community',
            actionLabel: 'See all',
            onAction: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CommunityScreen())),
          ),
          const SizedBox(height: 12),
          Column(
            children: trending.map(_postCard).toList(),
          ),
        ],
      ),
    );
  }

  Widget _postCard(CommunityPost p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NeonCard(
        child: Row(
          children: [
            GamerAvatar(name: p.author.gamerTag, imageUrl: p.author.avatarUrl, radius: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(p.author.gamerTag, style: AppTextStyles.label.copyWith(fontSize: 13)),
                      if (p.author.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified, size: 13, color: AppColors.cyan),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(p.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.favorite, color: AppColors.magenta, size: 16),
            const SizedBox(width: 4),
            Text(AppFormatters.compact(p.likes),
                style: AppTextStyles.label.copyWith(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
