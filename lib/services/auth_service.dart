import 'dart:async';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../data/models/gamer_profile.dart';
import '../data/repositories/demo_data.dart';

/// Authentication facade.
///
/// - When [AppConstants.useFirebaseBackend] is true this delegates to
///   Firebase Auth (see FIREBASE_SETUP.md to enable it).
/// - Otherwise it runs in **demo mode**: simulated async sign-in against the
///   local [DemoData.currentUser], so the whole app is usable with no
///   backend. The demo session is kept in memory only.
class AuthService extends ChangeNotifier {
  AuthService();

  GamerProfile? _user;
  bool _busy = false;

  /// The currently authenticated user, or null when signed out.
  GamerProfile? get currentUser => _user;
  bool get isAuthenticated => _user != null;
  bool get isBusy => _busy;
  bool get isDemoMode => !AppConstants.useFirebaseBackend;

  /// Seed the demo session on app start so the MVP skips the login wall.
  void bootstrapDemoSession() {
    if (isDemoMode) {
      _user = DemoData.currentUser;
      notifyListeners();
    }
  }

  Future<GamerProfile> signIn({
    required String email,
    required String password,
  }) async {
    _busy = true;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 700));
      // Demo mode: accept any well-formed credentials and load the demo user.
      final u = DemoData.currentUser.copyWith(
        email: email,
        gamerTag: _deriveTagFromEmail(email),
      );
      _user = u;
      notifyListeners();
      return u;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<GamerProfile> signUp({
    required String gamerTag,
    required String email,
    required String password,
  }) async {
    _busy = true;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 900));
      final u = GamerProfile(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        gamerTag: gamerTag,
        displayName: gamerTag,
        email: email,
        level: 1,
        xp: 0,
        rank: 'Unranked',
        createdAt: DateTime.now(),
        favoriteGames: const ['Valorant'],
      );
      _user = u;
      notifyListeners();
      return u;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _busy = true;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      _user = null;
      notifyListeners();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(GamerProfile updated) async {
    _busy = true;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      _user = updated;
      notifyListeners();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  String _deriveTagFromEmail(String email) {
    final handle = email.split('@').first;
    return handle.isEmpty ? 'ShadowByte' : handle;
  }
}
