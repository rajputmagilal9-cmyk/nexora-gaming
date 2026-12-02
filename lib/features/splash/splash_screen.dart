import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/nexora_logo.dart';
import '../../services/auth_service.dart';
import '../auth/auth_screen.dart';
import '../../navigation/main_nav.dart';

/// Animated splash: draws the NEXORA logo progressively, then routes to the
/// auth screen or the main nav depending on session state.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
    _goNext();
  }

  Future<void> _goNext() async {
    await Future.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;
    final auth = context.read<AuthService>();
    auth.bootstrapDemoSession();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            auth.isAuthenticated ? const MainNav() : const AuthScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.4),
            radius: 1.4,
            colors: [Color(0x44A020F0), AppColors.background],
            stops: [0.0, 0.6],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _c,
                builder: (_, __) => NexoraLogo(
                  size: 150,
                  progress: _c.value,
                  glow: true,
                ),
              )
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .scale(begin: const Offset(0.85, 0.85), duration: 500.ms),
              const SizedBox(height: 28),
              Text(
                AppConstants.appName,
                style: AppTextStyles.display.copyWith(
                  fontSize: 30,
                  foreground: Paint()
                    ..shader = const LinearGradient(
                      colors: [
                        AppColors.cyan,
                        AppColors.neonPurple,
                      ],
                    ).createShader(
                      const Rect.fromLTWH(0, 0, 320, 60),
                    ),
                ),
              ).animate().fadeIn(delay: 400.ms, duration: 500.ms),
              const SizedBox(height: 8),
              Text(
                AppConstants.appTagline,
                style: AppTextStyles.label
                    .copyWith(color: AppColors.textSecondary, letterSpacing: 4),
              ).animate().fadeIn(delay: 700.ms, duration: 500.ms),
              const SizedBox(height: 48),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor:
                      const AlwaysStoppedAnimation(AppColors.cyan),
                  backgroundColor: AppColors.neonPurple.withValues(alpha: 0.3),
                ),
              ).animate().fadeIn(delay: 900.ms),
            ],
          ),
        ),
      ),
    );
  }
}
