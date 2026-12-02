import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/neon_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_kit.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

/// Settings and Help screen.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _haptics = true;
  bool _compactFeed = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final fs = context.watch<FirestoreService>();
    final user = auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Help')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _accountCard(user, auth, fs),
          const SizedBox(height: 16),
          _section('Preferences', [
            _switchTile('Push notifications', 'Tournament + social alerts', _pushNotifications,
                (v) => setState(() => _pushNotifications = v)),
            _switchTile('Email digest', 'Weekly recap to your inbox', _emailNotifications,
                (v) => setState(() => _emailNotifications = v)),
            _switchTile('Haptics', 'Vibration on key actions', _haptics,
                (v) => setState(() => _haptics = v)),
            _switchTile('Compact feed', 'Denser community posts', _compactFeed,
                (v) => setState(() => _compactFeed = v)),
          ]),
          const SizedBox(height: 16),
          _section('Privacy & safety', [
            _navTile('Blocked accounts', Icons.block, () {}),
            _navTile('Content preferences', Icons.shield_outlined, () {}),
            _navTile('Report a problem', Icons.report_outlined, () {}),
          ]),
          const SizedBox(height: 16),
          _section('Help & support', [
            _navTile('Help center', Icons.help_outline, () {}),
            _navTile('Community guidelines', Icons.menu_book_outlined, () {}),
            _navTile('Contact support', Icons.mail_outline, () {}),
            _navTile('Terms & privacy policy', Icons.description_outlined, () {}),
          ]),
          const SizedBox(height: 16),
          _aboutCard(),
          const SizedBox(height: 12),
          Center(
            child: Text('NEXORA GAMING · v${AppConstants.appVersion}',
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
          ),
        ],
      ),
    );
  }

  Widget _accountCard(user, AuthService auth, FirestoreService fs) {
    return NeonCard(
      accent: AppColors.neonPurple,
      glow: true,
      child: Row(
        children: [
          if (user != null) GamerAvatar(name: user.gamerTag, imageUrl: user.avatarUrl, radius: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.gamerTag ?? 'Guest',
                    style: AppTextStyles.heading.copyWith(fontSize: 16)),
                Text(user?.email ?? 'Not signed in',
                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 6),
                AccentTag(
                  label: auth.isDemoMode ? 'Demo mode (no backend)' : 'Live backend',
                  color: auth.isDemoMode ? AppColors.warning : AppColors.success,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return NeonCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
            child: SectionHeader(title: title),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _switchTile(String title, String sub, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      value: value,
      activeColor: AppColors.cyan,
      title: Text(title, style: AppTextStyles.label.copyWith(fontSize: 14)),
      subtitle: Text(sub, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 12)),
      onChanged: onChanged,
    );
  }

  Widget _navTile(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.cyan),
      title: Text(title, style: AppTextStyles.label.copyWith(fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: onTap,
    );
  }

  Widget _aboutCard() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'About NEXORA GAMING'),
          const SizedBox(height: 8),
          Text(
            'NEXORA GAMING is a premium esports companion — tournaments, '
            'community, an AI creator studio, a thumbnail maker and daily '
            'challenges. This build runs on local demo data so it works with '
            'zero backend. Flip the backend flag and follow BACKEND_TODO.md '
            'to go live with Firebase.',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
