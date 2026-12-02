import 'gamer_profile.dart';

/// A "looking for group" teammate listing posted by a gamer.
class TeammateListing {
  TeammateListing({
    required this.id,
    required this.gamer,
    required this.game,
    required this.role,
    required this.message,
    required this.postedAt,
    required this.region,
    this.skillTier = 'Any',
    this.lookingFor = 2,
    this.filled = 0,
    this.micRequired = false,
  });

  final String id;
  final GamerProfile gamer;
  final String game;
  final String role;
  final String message;
  final DateTime postedAt;
  final String region;
  final String skillTier;
  final int lookingFor;
  final int filled;
  final bool micRequired;

  bool get isFull => filled >= lookingFor;

  factory TeammateListing.fromMap(Map<String, dynamic> m, {String? id}) =>
      TeammateListing(
        id: id ?? (m['id'] as String?) ?? '',
        gamer: GamerProfile.fromMap(
          (m['gamer'] ?? const {}) as Map<String, dynamic>,
        ),
        game: (m['game'] as String?) ?? 'Valorant',
        role: (m['role'] as String?) ?? 'Flex',
        message: (m['message'] as String?) ?? '',
        postedAt: (m['postedAt'] is int)
            ? DateTime.fromMillisecondsSinceEpoch(m['postedAt'] as int)
            : DateTime.now(),
        region: (m['region'] as String?) ?? 'Global',
        skillTier: (m['skillTier'] as String?) ?? 'Any',
        lookingFor: (m['lookingFor'] as num?)?.toInt() ?? 2,
        filled: (m['filled'] as num?)?.toInt() ?? 0,
        micRequired: (m['micRequired'] as bool?) ?? false,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'gamerId': gamer.id,
        'game': game,
        'role': role,
        'message': message,
        'postedAt': postedAt.millisecondsSinceEpoch,
        'region': region,
        'skillTier': skillTier,
        'lookingFor': lookingFor,
        'filled': filled,
        'micRequired': micRequired,
      };
}
