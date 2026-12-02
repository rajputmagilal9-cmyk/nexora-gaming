import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/neon_button.dart';
import '../../core/widgets/nexora_logo.dart';
import '../../navigation/main_nav.dart';
import '../../services/auth_service.dart';

/// Login + Signup screen. A single tabbed form using [AuthService].
/// In demo mode any well-formed credentials succeed.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);
  final _loginKey = GlobalKey<FormState>();
  final _signUpKey = GlobalKey<FormState>();

  final _loginEmail = TextEditingController();
  final _loginPass = TextEditingController();
  final _signTag = TextEditingController();
  final _signEmail = TextEditingController();
  final _signPass = TextEditingController();

  bool _obscure = true;

  @override
  void dispose() {
    _tab.dispose();
    _loginEmail.dispose();
    _loginPass.dispose();
    _signTag.dispose();
    _signEmail.dispose();
    _signPass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_loginKey.currentState!.validate()) return;
    final auth = context.read<AuthService>();
    LoadingOverlay.show(context, message: 'Signing in…');
    try {
      await auth.signIn(
        email: _loginEmail.text.trim(),
        password: _loginPass.text,
      );
    } catch (e) {
      _toast('Sign-in failed: $e');
    } finally {
      LoadingOverlay.hide();
    }
    _route();
  }

  Future<void> _signUp() async {
    if (!_signUpKey.currentState!.validate()) return;
    final auth = context.read<AuthService>();
    LoadingOverlay.show(context, message: 'Creating your account…');
    try {
      await auth.signUp(
        gamerTag: _signTag.text.trim(),
        email: _signEmail.text.trim(),
        password: _signPass.text,
      );
    } catch (e) {
      _toast('Sign-up failed: $e');
    } finally {
      LoadingOverlay.hide();
    }
    _route();
  }

  void _route() {
    if (!mounted) return;
    final auth = context.read<AuthService>();
    if (auth.isAuthenticated) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNav()),
      );
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const NexoraLogo(size: 84, glow: true)
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .scale(begin: const Offset(0.9, 0.9)),
                  const SizedBox(height: 14),
                  Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.display.copyWith(fontSize: 26),
                  ).animate().fadeIn(delay: 150.ms),
                  const SizedBox(height: 4),
                  Text(
                    auth.isDemoMode
                        ? 'Demo mode — any email + 6-char password works'
                        : AppConstants.appTagline,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textSecondary),
                  ).animate().fadeIn(delay: 250.ms),
                  const SizedBox(height: 26),
                  _tabBar(),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: _tab.index == 0 ? 290 : 360,
                    child: TabBarView(
                      controller: _tab,
                      children: [
                        _loginForm(auth.isBusy),
                        _signUpForm(auth.isBusy),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.all(4),
      child: TabBar(
        controller: _tab,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: AppColors.purpleCyan,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: AppTextStyles.label.copyWith(fontSize: 14),
        tabs: const [
          Tab(text: 'LOGIN'),
          Tab(text: 'SIGN UP'),
        ],
        onTap: (_) => setState(() {}),
      ),
    );
  }

  Widget _loginForm(bool busy) {
    return Form(
      key: _loginKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(_loginEmail, 'Email', Icons.alternate_email,
              validator: AppValidators.email, keyboard: TextInputType.emailAddress),
          const SizedBox(height: 12),
          _field(_loginPass, 'Password', Icons.lock_outline,
              validator: AppValidators.password,
              obscure: _obscure,
              suffix: _eye()),
          const Spacer(),
          NeonButton(
            label: 'Login',
            icon: Icons.login,
            expanded: true,
            isLoading: busy,
            onPressed: _login,
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => _toast('Password reset is wired once Firebase is enabled.'),
            child: const Text('Forgot password?'),
          ),
        ],
      ),
    );
  }

  Widget _signUpForm(bool busy) {
    return Form(
      key: _signUpKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(_signTag, 'Gamer tag', Icons.sports_esports,
              validator: (v) => AppValidators.username(v)),
          const SizedBox(height: 12),
          _field(_signEmail, 'Email', Icons.alternate_email,
              validator: AppValidators.email, keyboard: TextInputType.emailAddress),
          const SizedBox(height: 12),
          _field(_signPass, 'Password', Icons.lock_outline,
              validator: AppValidators.password,
              obscure: _obscure,
              suffix: _eye()),
          const Spacer(),
          NeonButton(
            label: 'Create account',
            icon: Icons.rocket_launch,
            expanded: true,
            isLoading: busy,
            onPressed: _signUp,
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    String? Function(String?)? validator,
    bool obscure = false,
    TextInputType? keyboard,
    Widget? suffix,
  }) {
    return TextFormField(
      controller: c,
      validator: validator,
      obscureText: obscure,
      keyboardType: keyboard,
      style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.cyan, size: 20),
        suffixIcon: suffix,
      ),
    );
  }

  Widget _eye() => IconButton(
        icon: Icon(
          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.textMuted,
          size: 20,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      );
}
