import '../../core/utils/formatters.dart';

/// Tournament entity. The app ships demo data and a placeholder registration
/// flow — see BACKEND_TODO.md for what still needs a real backend. No
/// gambling, betting, or paid-entry prize mechanics are implemented.
class Tournament {
  Tournament({
    required this.id,
    required this.title,
    required this.game,
    required this.category,
    required this.format,
    required this.startsAt,
    required this.bannerColor,
    this.bannerUrl = '',
    this.organizer = 'NEXORA Esports',
    this.description = '',
    this.prizePool = '',
    this.entryRequirement = 'Open · free entry',
    this.region = 'Global',
    this.maxTeams = 16,
    this.registeredTeams = 0,
    this.status = TournamentStatus.upcoming,
    this.leaderboard = const [],
    this.matches = const [],
    this.bannerIcon = 'sports_esports',
  });

  final String id;
  final String title;
  final String game;
  final String category;
  final String format;
  final DateTime startsAt;
  final String bannerColor;
  final String bannerUrl;
  final String organizer;
  final String description;
  final String prizePool;
  final String entryRequirement;
  final String region;
  final int maxTeams;
  final int registeredTeams;
  final TournamentStatus status;
  final List<LeaderboardEntry> leaderboard;
  final List<TournamentMatch> matches;
  final String bannerIcon;

  String get slotsLeft => '${maxTeams - registeredTeams} slots left';
  String get startsIn => AppFormatters.countdown(startsAt.difference(DateTime.now()));
  double get fill => maxTeams == 0 ? 0 : registeredTeams / maxTeams;

  factory Tournament.fromMap(Map<String, dynamic> m, {String? id}) {
    final startsAt = (m['startsAt'] is int)
        ? DateTime.fromMillisecondsSinceEpoch(m['startsAt'] as int)
        : (m['startsAt'] is DateTime
            ? m['startsAt'] as DateTime
            : DateTime.now().add(const Duration(days: 3)));
    return Tournament(
      id: id ?? (m['id'] as String?) ?? '',
      title: (m['title'] as String?) ?? 'Tournament',
      game: (m['game'] as String?) ?? 'Valorant',
      category: (m['category'] as String?) ?? 'FPS',
      format: (m['format'] as String?) ?? '5v5 Single Elim',
      startsAt: startsAt,
      bannerColor: (m['bannerColor'] as String?) ?? '#A020F0',
      bannerUrl: (m['bannerUrl'] as String?) ?? '',
      organizer: (m['organizer'] as String?) ?? 'NEXORA Esports',
      description: (m['description'] as String?) ?? '',
      prizePool: (m['prizePool'] as String?) ?? '',
      entryRequirement:
          (m['entryRequirement'] as String?) ?? 'Open · free entry',
      region: (m['region'] as String?) ?? 'Global',
      maxTeams: (m['maxTeams'] as num?)?.toInt() ?? 16,
      registeredTeams: (m['registeredTeams'] as num?)?.toInt() ?? 0,
      status: TournamentStatus.values.firstWhere(
        (s) => s.name == (m['status'] as String?),
        orElse: () => TournamentStatus.upcoming,
      ),
      leaderboard: ((m['leaderboard'] ?? const []) as List)
          .map((e) => LeaderboardEntry.fromMap(e as Map<String, dynamic>))
          .toList(),
      matches: ((m['matches'] ?? const []) as List)
          .map((e) => TournamentMatch.fromMap(e as Map<String, dynamic>))
          .toList(),
      bannerIcon: (m['bannerIcon'] as String?) ?? 'sports_esports',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'game': game,
        'category': category,
        'format': format,
        'startsAt': startsAt.millisecondsSinceEpoch,
        'bannerColor': bannerColor,
        'bannerUrl': bannerUrl,
        'organizer': organizer,
        'description': description,
        'prizePool': prizePool,
        'entryRequirement': entryRequirement,
        'region': region,
        'maxTeams': maxTeams,
        'registeredTeams': registeredTeams,
        'status': status.name,
        'leaderboard': leaderboard.map((e) => e.toMap()).toList(),
        'matches': matches.map((e) => e.toMap()).toList(),
        'bannerIcon': bannerIcon,
      };
}

enum TournamentStatus { upcoming, live, completed }

class LeaderboardEntry {
  LeaderboardEntry({
    required this.rank,
    required this.teamName,
    required this.players,
    required this.points,
    this.wins = 0,
    this.losses = 0,
    this.region = 'Global',
  });

  final int rank;
  final String teamName;
  final List<String> players;
  final int points;
  final int wins;
  final int losses;
  final String region;

  factory LeaderboardEntry.fromMap(Map<String, dynamic> m) => LeaderboardEntry(
        rank: (m['rank'] as num?)?.toInt() ?? 0,
        teamName: (m['teamName'] as String?) ?? 'Team',
        players: ((m['players'] ?? const []) as List).cast<String>(),
        points: (m['points'] as num?)?.toInt() ?? 0,
        wins: (m['wins'] as num?)?.toInt() ?? 0,
        losses: (m['losses'] as num?)?.toInt() ?? 0,
        region: (m['region'] as String?) ?? 'Global',
      );

  Map<String, dynamic> toMap() => {
        'rank': rank,
        'teamName': teamName,
        'players': players,
        'points': points,
        'wins': wins,
        'losses': losses,
        'region': region,
      };
}

class TournamentMatch {
  TournamentMatch({
    required this.id,
    required this.round,
    required this.teamA,
    required this.teamB,
    required this.scheduledAt,
    this.scoreA,
    this.scoreB,
    this.status = MatchStatus.scheduled,
  });

  final String id;
  final String round;
  final String teamA;
  final String teamB;
  final DateTime scheduledAt;
  final int? scoreA;
  final int? scoreB;
  final MatchStatus status;

  String get scoreText =>
      status == MatchStatus.completed ? '$scoreA - $scoreB' : 'vs';

  factory TournamentMatch.fromMap(Map<String, dynamic> m) => TournamentMatch(
        id: (m['id'] as String?) ?? '',
        round: (m['round'] as String?) ?? 'Round 1',
        teamA: (m['teamA'] as String?) ?? 'Team A',
        teamB: (m['teamB'] as String?) ?? 'Team B',
        scheduledAt: (m['scheduledAt'] is int)
            ? DateTime.fromMillisecondsSinceEpoch(m['scheduledAt'] as int)
            : DateTime.now(),
        scoreA: (m['scoreA'] as num?)?.toInt(),
        scoreB: (m['scoreB'] as num?)?.toInt(),
        status: MatchStatus.values.firstWhere(
          (s) => s.name == (m['status'] as String?),
          orElse: () => MatchStatus.scheduled,
        ),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'round': round,
        'teamA': teamA,
        'teamB': teamB,
        'scheduledAt': scheduledAt.millisecondsSinceEpoch,
        'scoreA': scoreA,
        'scoreB': scoreB,
        'status': status.name,
      };
}

enum MatchStatus { scheduled, live, completed }
