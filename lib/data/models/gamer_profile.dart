/// A NEXORA gamer profile.
///
/// Maps 1:1 to the `users` Firestore collection. Kept dependency-free so it
/// serialises cleanly to/from Firestore maps and JSON.
class GamerProfile {
  GamerProfile({
    required this.id,
    required this.gamerTag,
    required this.displayName,
    this.email = '',
    this.avatarUrl = '',
    this.bio = '',
    this.country = '',
    this.mainGame = 'Valorant',
    this.rank = 'Diamond III',
    this.level = 1,
    this.xp = 0,
    this.followers = 0,
    this.following = 0,
    this.tournamentsPlayed = 0,
    this.tournamentsWon = 0,
    this.winRate = 0.0,
    this.isVerified = false,
    this.isOnline = false,
    this.favoriteGames = const [],
    this.socialLinks = const {},
    this.createdAt,
    this.stats = const {},
  });

  final String id;
  final String gamerTag;
  final String displayName;
  final String email;
  final String avatarUrl;
  final String bio;
  final String country;
  final String mainGame;
  final String rank;
  final int level;
  final int xp;
  final int followers;
  final int following;
  final int tournamentsPlayed;
  final int tournamentsWon;
  final double winRate;
  final bool isVerified;
  final bool isOnline;
  final List<String> favoriteGames;
  final Map<String, String> socialLinks;
  final DateTime? createdAt;
  final Map<String, dynamic> stats;

  factory GamerProfile.fromMap(Map<String, dynamic> m, {String? id}) =>
      GamerProfile(
        id: id ?? (m['id'] as String?) ?? '',
        gamerTag: (m['gamerTag'] as String?) ?? 'Player',
        displayName: (m['displayName'] as String?) ?? 'Player',
        email: (m['email'] as String?) ?? '',
        avatarUrl: (m['avatarUrl'] as String?) ?? '',
        bio: (m['bio'] as String?) ?? '',
        country: (m['country'] as String?) ?? '',
        mainGame: (m['mainGame'] as String?) ?? 'Valorant',
        rank: (m['rank'] as String?) ?? 'Unranked',
        level: (m['level'] as num?)?.toInt() ?? 1,
        xp: (m['xp'] as num?)?.toInt() ?? 0,
        followers: (m['followers'] as num?)?.toInt() ?? 0,
        following: (m['following'] as num?)?.toInt() ?? 0,
        tournamentsPlayed: (m['tournamentsPlayed'] as num?)?.toInt() ?? 0,
        tournamentsWon: (m['tournamentsWon'] as num?)?.toInt() ?? 0,
        winRate: (m['winRate'] as num?)?.toDouble() ?? 0.0,
        isVerified: (m['isVerified'] as bool?) ?? false,
        isOnline: (m['isOnline'] as bool?) ?? false,
        favoriteGames:
            ((m['favoriteGames'] ?? const []) as List).cast<String>(),
        socialLinks:
            Map<String, String>.from((m['socialLinks'] ?? const {}) as Map),
        createdAt: (m['createdAt'] is int)
            ? DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int)
            : (m['createdAt'] is DateTime ? m['createdAt'] as DateTime : null),
        stats: Map<String, dynamic>.from((m['stats'] ?? const {}) as Map),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'gamerTag': gamerTag,
        'displayName': displayName,
        'email': email,
        'avatarUrl': avatarUrl,
        'bio': bio,
        'country': country,
        'mainGame': mainGame,
        'rank': rank,
        'level': level,
        'xp': xp,
        'followers': followers,
        'following': following,
        'tournamentsPlayed': tournamentsPlayed,
        'tournamentsWon': tournamentsWon,
        'winRate': winRate,
        'isVerified': isVerified,
        'isOnline': isOnline,
        'favoriteGames': favoriteGames,
        'socialLinks': socialLinks,
        'createdAt': createdAt?.millisecondsSinceEpoch ??
            DateTime.now().millisecondsSinceEpoch,
        'stats': stats,
      };

  GamerProfile copyWith({
    String? gamerTag,
    String? displayName,
    String? avatarUrl,
    String? bio,
    String? country,
    String? mainGame,
    String? rank,
    int? level,
    int? xp,
    int? followers,
    int? following,
    int? tournamentsPlayed,
    int? tournamentsWon,
    double? winRate,
    bool? isVerified,
    bool? isOnline,
    List<String>? favoriteGames,
    Map<String, String>? socialLinks,
  }) =>
      GamerProfile(
        id: id,
        gamerTag: gamerTag ?? this.gamerTag,
        displayName: displayName ?? this.displayName,
        email: email,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        bio: bio ?? this.bio,
        country: country ?? this.country,
        mainGame: mainGame ?? this.mainGame,
        rank: rank ?? this.rank,
        level: level ?? this.level,
        xp: xp ?? this.xp,
        followers: followers ?? this.followers,
        following: following ?? this.following,
        tournamentsPlayed: tournamentsPlayed ?? this.tournamentsPlayed,
        tournamentsWon: tournamentsWon ?? this.tournamentsWon,
        winRate: winRate ?? this.winRate,
        isVerified: isVerified ?? this.isVerified,
        isOnline: isOnline ?? this.isOnline,
        favoriteGames: favoriteGames ?? this.favoriteGames,
        socialLinks: socialLinks ?? this.socialLinks,
        createdAt: createdAt,
        stats: stats,
      );
}
