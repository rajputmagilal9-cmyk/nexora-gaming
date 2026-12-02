import 'dart:async';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../data/models/app_notification.dart';
import '../data/models/challenge.dart';
import '../data/models/community_post.dart';
import '../data/models/gamer_profile.dart';
import '../data/models/news_article.dart';
import '../data/models/teammate.dart';
import '../data/models/tournament.dart';
import '../data/repositories/demo_data.dart';

/// Data-access facade over Cloud Firestore.
///
/// Demo-mode behaviour: keeps a mutable in-memory copy of [DemoData] so
/// likes, posts and registrations actually change in the UI between launches.
/// Flip [AppConstants.useFirebaseBackend] to true and implement the Firebase
/// branches (marked TODO below) to go live. See BACKEND_TODO.md.
class FirestoreService extends ChangeNotifier {
  FirestoreService();

  bool get isDemoMode => !AppConstants.useFirebaseBackend;

  // ---- in-memory demo state (demo mode only) ----
  final List<CommunityPost> _posts = List.of(DemoData.posts);
  final List<Tournament> _tournaments = List.of(DemoData.tournaments);
  final List<Challenge> _challenges = List.of(DemoData.challenges);
  final List<AppNotification> _notifications = List.of(DemoData.notifications);
  final List<TeammateListing> _teammates = List.of(DemoData.teammates);
  final Set<String> _registeredTournaments = <String>{};

  // ---- tournaments ----
  Future<List<Tournament>> getTournaments() async {
    await _delay;
    return List.of(_tournaments);
  }

  Future<Tournament?> getTournament(String id) async {
    await _delay;
    return _tournaments.firstWhere((t) => t.id == id,
        orElse: () => _tournaments.first);
  }

  Future<void> registerTeam(Tournament t, String teamName) async {
    await _delay;
    final i = _tournaments.indexWhere((x) => x.id == t.id);
    if (i >= 0 && !_registeredTournaments.contains(t.id)) {
      final cur = _tournaments[i];
      _tournaments[i] = Tournament(
        id: cur.id,
        title: cur.title,
        game: cur.game,
        category: cur.category,
        format: cur.format,
        startsAt: cur.startsAt,
        bannerColor: cur.bannerColor,
        bannerUrl: cur.bannerUrl,
        organizer: cur.organizer,
        description: cur.description,
        prizePool: cur.prizePool,
        entryRequirement: cur.entryRequirement,
        region: cur.region,
        maxTeams: cur.maxTeams,
        registeredTeams: cur.registeredTeams + 1,
        status: cur.status,
        leaderboard: cur.leaderboard,
        matches: cur.matches,
        bannerIcon: cur.bannerIcon,
      );
      _registeredTournaments.add(t.id);
      notifyListeners();
    }
  }

  bool isRegistered(Tournament t) => _registeredTournaments.contains(t.id);

  // ---- community ----
  Future<List<CommunityPost>> getPosts() async {
    await _delay;
    return List.of(_posts);
  }

  Future<void> createPost({
    required GamerProfile author,
    required String content,
    String imageUrl = '',
    List<String> tags = const [],
  }) async {
    await _delay;
    _posts.insert(
      0,
      CommunityPost(
        id: 'p_${DateTime.now().millisecondsSinceEpoch}',
        author: author,
        content: content,
        createdAt: DateTime.now(),
        imageUrl: imageUrl,
        tags: tags,
      ),
    );
    notifyListeners();
  }

  Future<void> toggleLike(CommunityPost post) async {
    await _delay;
    final i = _posts.indexWhere((p) => p.id == post.id);
    if (i < 0) return;
    final cur = _posts[i];
    final liked = !cur.likedByMe;
    _posts[i] = cur.copyWith(
      likedByMe: liked,
      likes: cur.likes + (liked ? 1 : -1),
    );
    notifyListeners();
  }

  Future<void> addComment(CommunityPost post, Comment comment) async {
    await _delay;
    final i = _posts.indexWhere((p) => p.id == post.id);
    if (i < 0) return;
    final cur = _posts[i];
    _posts[i] = cur.copyWith(comments: [...cur.comments, comment]);
    notifyListeners();
  }

  Future<void> reportPost(CommunityPost post) async {
    await _delay;
    final i = _posts.indexWhere((p) => p.id == post.id);
    if (i < 0) return;
    _posts[i] = _posts[i].copyWith(reported: true);
    notifyListeners();
  }

  // ---- challenges ----
  Future<List<Challenge>> getChallenges() async {
    await _delay;
    return List.of(_challenges);
  }

  Future<void> bumpChallenge(Challenge c) async {
    await _delay;
    final i = _challenges.indexWhere((x) => x.id == c.id);
    if (i < 0) return;
    final cur = _challenges[i];
    final next = cur.progress + 1;
    _challenges[i] =
        cur.copyWith(progress: next, completed: next >= cur.target);
    notifyListeners();
  }

  // ---- notifications ----
  Future<List<AppNotification>> getNotifications() async {
    await _delay;
    return List.of(_notifications);
  }

  Future<void> markAllRead() async {
    await _delay;
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(read: true);
    }
    notifyListeners();
  }

  int get unreadCount => _notifications.where((n) => !n.read).length;

  // ---- teammates ----
  Future<List<TeammateListing>> getTeammates() async {
    await _delay;
    return List.of(_teammates);
  }

  Future<void> createTeammateListing({
    required GamerProfile gamer,
    required String game,
    required String role,
    required String message,
    required String region,
    String skillTier = 'Any',
    int lookingFor = 1,
    bool micRequired = false,
  }) async {
    await _delay;
    _teammates.insert(
      0,
      TeammateListing(
        id: 'tm_${DateTime.now().millisecondsSinceEpoch}',
        gamer: gamer,
        game: game,
        role: role,
        message: message,
        postedAt: DateTime.now(),
        region: region,
        skillTier: skillTier,
        lookingFor: lookingFor,
        filled: 0,
        micRequired: micRequired,
      ),
    );
    notifyListeners();
  }

  Future<void> joinListing(TeammateListing l) async {
    await _delay;
    final i = _teammates.indexWhere((x) => x.id == l.id);
    if (i < 0) return;
    final cur = _teammates[i];
    if (cur.isFull) return;
    // Demo: increment filled by reconstructing (TeammateListing is immutable
    // without a copyWith, so re-insert).
    _teammates[i] = TeammateListing(
      id: cur.id,
      gamer: cur.gamer,
      game: cur.game,
      role: cur.role,
      message: cur.message,
      postedAt: cur.postedAt,
      region: cur.region,
      skillTier: cur.skillTier,
      lookingFor: cur.lookingFor,
      filled: cur.filled + 1,
      micRequired: cur.micRequired,
    );
    notifyListeners();
  }

  // ---- static lookups ----
  List<GamerProfile> get popularGamers => List.of(DemoData.popularGamers);
  List<NewsArticle> get news => List.of(DemoData.news);
  List<String> get gameCategories => DemoData.gameCategories;

  // ---- helpers ----
  Future<void> get _delay =>
      Future.delayed(const Duration(milliseconds: 350));
}
