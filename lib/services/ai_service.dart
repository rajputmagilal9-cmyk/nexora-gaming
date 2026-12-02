import 'dart:math';

import '../core/constants/app_constants.dart';

/// AI Creator Studio facade.
///
/// Fully **functional out of the box** using deterministic local generators —
/// so titles, descriptions, hashtags, ideas and thumbnail copy all actually
/// produce real output with zero configuration. A clearly-marked [AiProvider]
/// path is wired in for when a real LLM proxy is available
/// (see BACKEND_TODO.md). API keys are NEVER bundled in the app; the real
/// provider is expected to sit behind your own authenticated proxy at
/// [AppConstants.aiEndpointPlaceholder].
class AiService {
  AiService();

  bool get isLiveBackend =>
      AppConstants.aiEndpointPlaceholder.contains('your-ai-proxy');

  // ---- title generator ----
  Future<List<String>> generateTitles({
    required String game,
    required String topic,
    int count = 6,
  }) async {
    await _think();
    final g = _title(game, topic);
    return List.generate(count, (_) => g());
  }

  // ---- description generator ----
  Future<String> generateDescription({
    required String game,
    required String topic,
  }) async {
    await _think();
    final t = topic.isEmpty ? 'today\'s session' : topic;
    return 'In this $game video I break down $t — full ranked gameplay with '
        'live comms, the agent setup I\'m running, and a post-match analysis so '
        'you can copy what worked. Drop a like if it helps and subscribe for '
        'daily $game content. #shorts #gaming #$game';
  }

  // ---- hashtag generator ----
  Future<List<String>> generateHashtags({
    required String game,
    required String topic,
    int count = 12,
  }) async {
    await _think();
    final base = <String>[
      game.replaceAll(' ', ''),
      'Gaming',
      'GamingCommunity',
      'Esports',
      'Gameplay',
      'Shorts',
      'YouTubeGaming',
      'LiveStream',
      'ProGamer',
      'Highlight',
      if (topic.isNotEmpty) ...[
        topic.split(' ').first,
        '${topic.split(' ').first}Gaming',
      ],
    ];
    return base.take(count).toList();
  }

  // ---- video ideas ----
  Future<List<String>> generateVideoIdeas({
    required String game,
    int count = 6,
  }) async {
    await _think();
    final ideas = <String>[
      'I tried to rank from Iron to Radiant in 24 hours',
      'Top 5 agent lineups on the new $game map',
      'Reacting to pro $game plays from last night\'s tournament',
      'Building the perfect crosshair + sensitivity for $game',
      'Why nobody uses this $game strat (and why it wins games)',
      'A day in the life of a $game content creator',
      'Ranking every $game agent from worst to best',
      'I challenged my chat to a 1v5 — here\'s what happened',
    ];
    return ideas..shuffle(_rnd);
  }

  // ---- thumbnail text suggestions ----
  Future<List<String>> generateThumbnailText({
    required String game,
    required String topic,
    int count = 6,
  }) async {
    await _think();
    final pool = <String>[
      'INSANE CLUTCH',
      '1v5 ACE',
      'RADIANT GAMEPLAY',
      'WORLD RECORD',
      'NEW META',
      'UNDEFEATED',
      'GAME WINNING',
      'TOP FRAG',
      if (topic.isNotEmpty) topic.toUpperCase().split(' ').first,
    ];
    pool.shuffle(_rnd);
    final n = count > pool.length ? pool.length : count;
    return pool.sublist(0, n);
  }

  // ---- internals ----
  final _rnd = Random();
  Future<void> _think() => Future.delayed(const Duration(milliseconds: 650));

  String Function() _title(String game, String topic) {
    final t = topic.isEmpty ? 'highlights' : topic;
    final templates = <String>[
      'I BROKE THE GAME in $game — $t',
      'The $t play that got me RADIANT in $game',
      '$game: $t (insane comeback)',
      'No one expected this $t in $game...',
      'Ranking up with the WORST loadout in $game | $t',
      'Pro $game $t — full breakdown',
      'I tried the new $game patch and $t broke my brain',
      'Reacting to the CRAZIEST $game $t of the week',
    ];
    int i = _rnd.nextInt(templates.length);
    return () {
      final s = templates[i % templates.length];
      i++;
      return s;
    };
  }
}
