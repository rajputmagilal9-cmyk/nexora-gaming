import '../models/app_notification.dart';
import '../models/challenge.dart';
import '../models/community_post.dart';
import '../models/gamer_profile.dart';
import '../models/news_article.dart';
import '../models/teammate.dart';
import '../models/tournament.dart';

/// In-memory demo data used by every screen when
/// [AppConstants.useFirebaseBackend] is false. Realistic seed content so the
/// MVP looks alive with zero backend setup.
///
/// NOTE: This data lives in memory only and resets on every app launch. Wire
/// the Firestore services (see BACKEND_TODO.md) to persist it online.
class DemoData {
  DemoData._();

  // ---- the signed-in demo user (shown on Home + Profile) ----
  static GamerProfile currentUser = GamerProfile(
    id: 'u_demo',
    gamerTag: 'ShadowByte',
    displayName: 'Alex Rivera',
    email: 'shadowbyte@nexora.gg',
    avatarUrl: '',
    bio: 'Valorant Duelist · grinding Radiant · content creator on the side.',
    country: 'United States',
    mainGame: 'Valorant',
    rank: 'Diamond III',
    level: 47,
    xp: 18420,
    followers: 12480,
    following: 312,
    tournamentsPlayed: 38,
    tournamentsWon: 11,
    winRate: 0.61,
    isVerified: true,
    isOnline: true,
    favoriteGames: ['Valorant', 'Apex Legends', 'Call of Duty: Warzone'],
    socialLinks: {
      'twitch': 'twitch.tv/shadowbyte',
      'youtube': 'youtube.com/@shadowbyte',
      'twitter': '@shadowbyte',
    },
    createdAt: DateTime(2024, 3, 12),
    stats: {
      'headshotPct': 31.4,
      'kd': 1.42,
      'hoursPlayed': 1284,
      'matches': 2480,
    },
  );

  static final List<GamerProfile> popularGamers = [
    GamerProfile(
      id: 'u_1',
      gamerTag: 'NovaStrike',
      displayName: 'Mia Chen',
      rank: 'Radiant',
      level: 88,
      followers: 98200,
      isVerified: true,
      isOnline: true,
      mainGame: 'Valorant',
      favoriteGames: ['Valorant', 'Overwatch 2'],
      bio: 'Pro duelist · NEXORA签约选手',
    ),
    GamerProfile(
      id: 'u_2',
      gamerTag: 'Vortex',
      displayName: 'Liam Park',
      rank: 'Apex Predator',
      level: 72,
      followers: 54100,
      isVerified: true,
      mainGame: 'Apex Legends',
      favoriteGames: ['Apex Legends'],
    ),
    GamerProfile(
      id: 'u_3',
      gamerTag: 'PhantomGG',
      displayName: 'Sara Ali',
      rank: 'Grandmaster',
      level: 65,
      followers: 41200,
      mainGame: 'League of Legends',
      favoriteGames: ['League of Legends', 'Teamfight Tactics'],
    ),
    GamerProfile(
      id: 'u_4',
      gamerTag: 'RogueByte',
      displayName: 'Diego Santos',
      rank: 'Champion',
      level: 58,
      followers: 33800,
      mainGame: 'Call of Duty: Warzone',
      favoriteGames: ['Call of Duty: Warzone'],
    ),
  ];

  static final List<Tournament> tournaments = [
    Tournament(
      id: 't_1',
      title: 'NEXORA Valorant Spring Cup',
      game: 'Valorant',
      category: 'FPS',
      format: '5v5 · Single Elim',
      startsAt: DateTime.now().add(const Duration(days: 2, hours: 4)),
      bannerColor: '#A020F0',
      organizer: 'NEXORA Esports',
      description:
          'Sixteen of the best amateur squads clash for the Spring Cup trophy '
          'and a feature spot on the NEXORA stream. Free entry, open bracket.',
      prizePool: '\$5,000 in gear + trophies',
      region: 'NA · EU',
      maxTeams: 16,
      registeredTeams: 11,
      status: TournamentStatus.upcoming,
      bannerIcon: 'sports_esports',
      leaderboard: [
        LeaderboardEntry(rank: 1, teamName: 'Velocity', players: ['NovaStrike', 'Jett', 'Raze', 'Sage', 'Cypher'], points: 1480, wins: 7, losses: 1),
        LeaderboardEntry(rank: 2, teamName: 'Phantom Five', players: ['PhantomGG', 'Omen', 'Skye', 'Reyna', 'Killjoy'], points: 1320, wins: 6, losses: 2),
        LeaderboardEntry(rank: 3, teamName: 'Neon Wolves', players: ['Vortex', 'Astra', 'Breach', 'Brim', 'Chamber'], points: 1190, wins: 5, losses: 3),
        LeaderboardEntry(rank: 4, teamName: 'ShadowByte Squad', players: ['ShadowByte', 'Gekko', 'Fade', 'Harbor', 'Yoru'], points: 1040, wins: 4, losses: 4),
      ],
      matches: [
        TournamentMatch(id: 'm1', round: 'Quarterfinal', teamA: 'Velocity', teamB: 'Neon Wolves', scheduledAt: DateTime.now().add(const Duration(days: 2, hours: 4)), status: MatchStatus.scheduled),
        TournamentMatch(id: 'm2', round: 'Quarterfinal', teamA: 'Phantom Five', teamB: 'ShadowByte Squad', scheduledAt: DateTime.now().add(const Duration(days: 2, hours: 7)), status: MatchStatus.scheduled),
        TournamentMatch(id: 'm3', round: 'Semifinal', teamA: 'Velocity', teamB: 'TBD', scheduledAt: DateTime.now().add(const Duration(days: 3, hours: 2)), status: MatchStatus.scheduled),
      ],
    ),
    Tournament(
      id: 't_2',
      title: 'Apex Predator Showdown',
      game: 'Apex Legends',
      category: 'Battle Royale',
      format: '3v3 · Trios',
      startsAt: DateTime.now().add(const Duration(hours: 18)),
      bannerColor: '#00C2FF',
      organizer: 'ApexNexus',
      description: 'Live now — 30 trios drop into Worlds Edge for a 6-hour marathon.',
      prizePool: 'In-game cosmetics + badges',
      region: 'Global',
      maxTeams: 30,
      registeredTeams: 30,
      status: TournamentStatus.live,
      bannerIcon: 'whatshot',
      leaderboard: [
        LeaderboardEntry(rank: 1, teamName: 'Storm Trio', players: ['Vortex', 'Ash', 'Wraith'], points: 2100, wins: 5, losses: 0),
        LeaderboardEntry(rank: 2, teamName: 'Recon Kings', players: ['Pathy', 'Loba', 'Seer'], points: 1880, wins: 4, losses: 1),
      ],
      matches: [
        TournamentMatch(id: 'm4', round: 'Game 5', teamA: 'Storm Trio', teamB: 'Recon Kings', scheduledAt: DateTime.now().add(const Duration(hours: 1)), status: MatchStatus.live),
      ],
    ),
    Tournament(
      id: 't_3',
      title: 'Warzone Weekend Open',
      game: 'Call of Duty: Warzone',
      category: 'Battle Royale',
      format: 'Solo · BR',
      startsAt: DateTime.now().add(const Duration(days: 5)),
      bannerColor: '#19F5FF',
      organizer: 'CODZone',
      description: '150 solos, single lobby, kill-race format. Top 10 qualify for finals.',
      prizePool: 'Featured spotlight + gear',
      region: 'Global',
      maxTeams: 150,
      registeredTeams: 86,
      status: TournamentStatus.upcoming,
      bannerIcon: 'military_tech',
      leaderboard: const [],
      matches: const [],
    ),
    Tournament(
      id: 't_4',
      title: 'LoL Rift Rumble',
      game: 'League of Legends',
      category: 'MOBA',
      format: '5v5 · Bo3',
      startsAt: DateTime.now().subtract(const Duration(days: 2)),
      bannerColor: '#FF2E97',
      organizer: 'RiftLeague',
      description: 'Completed last weekend. GG to all teams.',
      prizePool: '\$2,500',
      region: 'EU',
      maxTeams: 8,
      registeredTeams: 8,
      status: TournamentStatus.completed,
      bannerIcon: 'hub',
      leaderboard: [
        LeaderboardEntry(rank: 1, teamName: 'Phantom Five', players: ['PhantomGG', 'Mid', 'Jungle', 'ADC', 'Support'], points: 1600, wins: 4, losses: 0),
        LeaderboardEntry(rank: 2, teamName: 'Rift Reapers', players: ['Top', 'Mid', 'Jungle', 'ADC', 'Support'], points: 1200, wins: 2, losses: 2),
      ],
      matches: [
        TournamentMatch(id: 'm5', round: 'Final', teamA: 'Phantom Five', teamB: 'Rift Reapers', scheduledAt: DateTime.now().subtract(const Duration(days: 2)), scoreA: 2, scoreB: 0, status: MatchStatus.completed),
      ],
    ),
  ];

  static final List<CommunityPost> posts = [
    CommunityPost(
      id: 'p_1',
      author: popularGamers[0],
      content:
          'Just hit Radiant 🔥 thank you to everyone who raided the stream last night. New agent breakdown video drops tomorrow — drop a follow on YouTube!',
      createdAt: DateTime.now().subtract(const Duration(minutes: 42)),
      likes: 1280,
      tags: const ['Valorant', 'Radiant', 'Stream'],
      comments: [
        Comment(id: 'c1', author: popularGamers[3], content: 'Congrats Nova! Insane climb.', createdAt: DateTime.now().subtract(const Duration(minutes: 30))),
        Comment(id: 'c2', author: popularGamers[1], content: 'Learning the new lineup now 💪', createdAt: DateTime.now().subtract(const Duration(minutes: 12))),
      ],
    ),
    CommunityPost(
      id: 'p_2',
      author: popularGamers[1],
      content:
          'Apex Predator Showdown is LIVE in the Tournament Zone. We\'re leading the lobby — come watch the storm trio cook. Linking the stream in comments.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      likes: 640,
      tags: const ['ApexLegends', 'Tournament'],
      comments: const [],
    ),
    CommunityPost(
      id: 'p_3',
      author: popularGamers[2],
      content:
          'Looking for a duo for ranked LoL tonight around 9pm GMT. Currently GM, aiming for Challenger. Mic required, no tilt please 🙏',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      likes: 88,
      tags: const ['LoL', 'LFG'],
      comments: [
        Comment(id: 'c3', author: popularGamers[3], content: 'I\'m down, D1 peak.', createdAt: DateTime.now().subtract(const Duration(hours: 4))),
      ],
    ),
  ];

  static final List<Challenge> challenges = [
    Challenge(id: 'ch_1', title: 'Win 3 Ranked Matches', description: 'Climb the ladder — win 3 ranked games today.', xpReward: 250, game: 'Valorant', type: ChallengeType.daily, expiresAt: DateTime.now().add(const Duration(hours: 10)), target: 3, progress: 1),
    Challenge(id: 'ch_2', title: 'Land 50 Headshots', description: 'Precision drill. Track your headshots across any FPS.', xpReward: 180, game: 'Any FPS', type: ChallengeType.daily, expiresAt: DateTime.now().add(const Duration(hours: 10)), target: 50, progress: 12),
    Challenge(id: 'ch_3', title: 'Play 1 Community Tournament', description: 'Register and play in any open tournament this week.', xpReward: 400, game: 'Any', type: ChallengeType.weekly, expiresAt: DateTime.now().add(const Duration(days: 4)), target: 1, progress: 0),
    Challenge(id: 'ch_4', title: 'Create a Thumbnail', description: 'Design a thumbnail for your latest clip in the Thumbnail Maker.', xpReward: 120, game: 'Creator', type: ChallengeType.special, expiresAt: DateTime.now().add(const Duration(days: 1)), target: 1, progress: 0),
  ];

  static final List<AppNotification> notifications = [
    AppNotification(id: 'n_1', title: 'Tournament starts soon', body: 'NEXORA Valorant Spring Cup starts in 2 days. Check your bracket.', type: NotificationType.tournament, createdAt: DateTime.now().subtract(const Duration(minutes: 20)), actionLabel: 'View bracket', payloadId: 't_1'),
    AppNotification(id: 'n_2', title: 'NovaStrike followed you', body: '@NovaStrike is now following you. Say hi!', type: NotificationType.social, createdAt: DateTime.now().subtract(const Duration(hours: 3))),
    AppNotification(id: 'n_3', title: 'Daily challenge ready', body: 'Win 3 ranked matches to earn 250 XP.', type: NotificationType.challenge, createdAt: DateTime.now().subtract(const Duration(hours: 6)), actionLabel: 'Go', payloadId: 'ch_1'),
    AppNotification(id: 'n_4', title: 'Welcome to NEXORA', body: 'Your gamer profile is live. Complete it to unlock tournaments.', type: NotificationType.system, createdAt: DateTime.now().subtract(const Duration(days: 1))),
  ];

  static final List<TeammateListing> teammates = [
    TeammateListing(id: 'tm_1', gamer: popularGamers[2], game: 'League of Legends', role: 'Duo (Mid/ADC)', message: 'GM looking for Challenger push tonight. No tilt, mic on.', postedAt: DateTime.now().subtract(const Duration(minutes: 15)), region: 'EU West', skillTier: 'Grandmaster', lookingFor: 1, filled: 0, micRequired: true),
    TeammateListing(id: 'tm_2', gamer: popularGamers[3], game: 'Call of Duty: Warzone', role: 'Quads fill', message: 'Need 2 for rebirth quads, sweaty but chill.', postedAt: DateTime.now().subtract(const Duration(hours: 1)), region: 'NA East', skillTier: 'Champion', lookingFor: 2, filled: 1),
    TeammateListing(id: 'tm_3', gamer: popularGamers[0], game: 'Valorant', role: '5th (Flex)', message: 'Comp run to Immortal, need a flexible 5th with comms.', postedAt: DateTime.now().subtract(const Duration(hours: 4)), region: 'NA West', skillTier: 'Radiant', lookingFor: 1, filled: 0, micRequired: true),
    TeammateListing(id: 'tm_4', gamer: popularGamers[1], game: 'Apex Legends', role: 'Trio', message: 'Predators grind, ranked only, mic required.', postedAt: DateTime.now().subtract(const Duration(hours: 8)), region: 'Global', skillTier: 'Apex Predator', lookingFor: 1, filled: 0, micRequired: true),
  ];

  static final List<NewsArticle> news = [
    NewsArticle(id: 'news_1', title: 'Valorant 2026 Champions Tour format revealed', summary: 'Riot unveils a reworked VCT circuit with three international splits and a return of the Game Changers LAN finals.', source: 'NEXORA News', publishedAt: DateTime.now().subtract(const Duration(hours: 3)), category: 'Esports', readTimeMin: 4),
    NewsArticle(id: 'news_2', title: 'Apex Legends adds new ranked system', summary: 'Respawn drops the RP model for a tiered ladder with promotion series at every breakpoint.', source: 'NEXORA News', publishedAt: DateTime.now().subtract(const Duration(hours: 8)), category: 'Patch', readTimeMin: 3),
    NewsArticle(id: 'news_3', title: 'Top streamers announce charity tournament', summary: 'A coalition of creators will host a 48-hour relay for children\'s hospitals next month.', source: 'Community Wire', publishedAt: DateTime.now().subtract(const Duration(days: 1)), category: 'Community', readTimeMin: 2),
  ];

  /// Game categories used to filter the Tournament Zone.
  static const List<String> gameCategories = [
    'All',
    'FPS',
    'Battle Royale',
    'MOBA',
    'Sports',
    'Strategy',
  ];

  /// Thumbnail Maker templates (palette + label + icon).
  static const List<ThumbnailTemplate> thumbnailTemplates = [
    ThumbnailTemplate(id: 'tp_1', name: 'Neon Hex', bg: '#0A0A14', accent: '#19F5FF', label: 'INSANE CLUTCH'),
    ThumbnailTemplate(id: 'tp_2', name: 'Purple Storm', bg: '#120020', accent: '#A020F0', label: 'RADIANT GAMEPLAY'),
    ThumbnailTemplate(id: 'tp_3', name: 'Electric Blue', bg: '#001827', accent: '#00C2FF', label: '1V5 ACE'),
    ThumbnailTemplate(id: 'tp_4', name: 'Magenta Heat', bg: '#1A0014', accent: '#FF2E97', label: 'WORLD RECORD'),
  ];
}

/// A thumbnail template used by the Thumbnail Maker screen.
class ThumbnailTemplate {
  const ThumbnailTemplate({
    required this.id,
    required this.name,
    required this.bg,
    required this.accent,
    required this.label,
  });

  final String id;
  final String name;
  final String bg;
  final String accent;
  final String label;
}
