import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/widgets/gradient_background.dart';
import '../features/ai_studio/ai_studio_screen.dart';
import '../features/community/community_screen.dart';
import '../features/home/home_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/tournament/tournament_screen.dart';

/// Root scaffold with the 5-tab bottom navigation:
/// Home · Tournament · Community · AI Studio · Profile.
///
/// Secondary screens (Teammates, Challenges, Notifications, Settings,
/// Thumbnail Maker) are pushed onto the root navigator by their respective
/// entry points.
class MainNav extends StatefulWidget {
  const MainNav({super.key});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _index = 0;

  late final List<Widget> _screens = const [
    HomeScreen(),
    TournamentScreen(),
    CommunityScreen(),
    AiStudioScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        child: IndexedStack(index: _index, children: _screens),
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: [
            BoxShadow(
              color: AppColors.neonPurple.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: GNav(
            selectedIndex: _index,
            onTabChange: (i) => setState(() => _index = i),
            gap: 8,
            color: AppColors.textMuted,
            activeColor: AppColors.cyan,
            tabBackgroundColor: AppColors.neonPurple.withValues(alpha: 0.22),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            textStyle: AppTextStyles.label.copyWith(fontSize: 12),
            tabs: [
              GButton(icon: Icons.home_outlined, text: 'Home'),
              GButton(icon: Icons.emoji_events_outlined, text: 'Tournament'),
              GButton(icon: Icons.groups_2_outlined, text: 'Community'),
              GButton(icon: Icons.auto_awesome_outlined, text: 'AI Studio'),
              GButton(icon: Icons.person_outline, text: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}
