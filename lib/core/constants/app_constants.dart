/// Global app-wide constants for NEXORA GAMING.
class AppConstants {
  AppConstants._();

  static const String appName = 'NEXORA GAMING';
  static const String appTagline = 'Play. Compete. Create.';
  static const String appVersion = '1.0.0';

  /// Firestore collection names. Centralised so rules & code stay in sync.
  static const String colUsers = 'users';
  static const String colTournaments = 'tournaments';
  static const String colPosts = 'posts';
  static const String colChallenges = 'challenges';
  static const String colNotifications = 'notifications';
  static const String colTeammates = 'teammates';
  static const String colNews = 'news';

  /// Feature flags. When [useFirebaseBackend] is false the app runs entirely
  /// on local demo data so the MVP works with zero backend setup.
  static const bool useFirebaseBackend = false;

  /// AI endpoint placeholder. Replace with a real provider + key on the
  /// server side (see BACKEND_TODO.md). NEVER ship a key in the app.
  static const String aiEndpointPlaceholder =
      'https://your-ai-proxy.example.com/v1/generate';

  /// Storage paths for Firebase Storage.
  static const String storageAvatars = 'avatars';
  static const String storagePostImages = 'posts';
  static const String storageThumbnails = 'thumbnails';

  /// Default page sizes for paginated lists.
  static const int defaultPageSize = 20;

  /// Animation durations.
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 560);

  /// Gradients used across the app (kept here for reuse outside the theme too).
  static const List<double> neonGradientStops = [0.0, 0.5, 1.0];
}
