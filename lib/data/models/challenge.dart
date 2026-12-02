/// A daily gaming challenge with XP + progress tracking.
class Challenge {
  Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.game,
    required this.type,
    required this.expiresAt,
    this.target = 1,
    this.progress = 0,
    this.completed = false,
    this.icon = 'bolt',
  });

  final String id;
  final String title;
  final String description;
  final int xpReward;
  final String game;
  final ChallengeType type;
  final DateTime expiresAt;
  final int target;
  final int progress;
  final bool completed;
  final String icon;

  double get progressPct =>
      target == 0 ? 0 : (progress / target).clamp(0.0, 1.0);

  factory Challenge.fromMap(Map<String, dynamic> m, {String? id}) => Challenge(
        id: id ?? (m['id'] as String?) ?? '',
        title: (m['title'] as String?) ?? 'Challenge',
        description: (m['description'] as String?) ?? '',
        xpReward: (m['xpReward'] as num?)?.toInt() ?? 50,
        game: (m['game'] as String?) ?? 'Any',
        type: ChallengeType.values.firstWhere(
          (t) => t.name == (m['type'] as String?),
          orElse: () => ChallengeType.daily,
        ),
        expiresAt: (m['expiresAt'] is int)
            ? DateTime.fromMillisecondsSinceEpoch(m['expiresAt'] as int)
            : DateTime.now().add(const Duration(hours: 20)),
        target: (m['target'] as num?)?.toInt() ?? 1,
        progress: (m['progress'] as num?)?.toInt() ?? 0,
        completed: (m['completed'] as bool?) ?? false,
        icon: (m['icon'] as String?) ?? 'bolt',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'xpReward': xpReward,
        'game': game,
        'type': type.name,
        'expiresAt': expiresAt.millisecondsSinceEpoch,
        'target': target,
        'progress': progress,
        'completed': completed,
        'icon': icon,
      };

  Challenge copyWith({int? progress, bool? completed}) => Challenge(
        id: id,
        title: title,
        description: description,
        xpReward: xpReward,
        game: game,
        type: type,
        expiresAt: expiresAt,
        target: target,
        progress: progress ?? this.progress,
        completed: completed ?? this.completed,
        icon: icon,
      );
}

enum ChallengeType { daily, weekly, special }
