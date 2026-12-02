import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/neon_card.dart';
import '../../data/models/app_notification.dart';
import '../../services/firestore_service.dart';

/// Notifications screen.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<AppNotification>> _load;

  @override
  void initState() {
    super.initState();
    _load = context.read<FirestoreService>().getNotifications();
  }

  Future<void> _refresh() async {
    setState(() => _load = context.read<FirestoreService>().getNotifications());
    await _load;
  }

  @override
  Widget build(BuildContext context) {
    final fs = context.watch<FirestoreService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await fs.markAllRead();
              _refresh();
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: FutureBuilder<List<AppNotification>>(
        future: _load,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: AppColors.cyan));
          }
          if (snap.hasError || snap.data == null) {
            return const EmptyState(message: 'Could not load notifications.');
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const EmptyState(message: 'You\'re all caught up!');
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final n = list[i];
              return NeonCard(
                accent: n.read ? AppColors.cardBorder : _color(n.type),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: _color(n.type).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _color(n.type).withValues(alpha: 0.4)),
                      ),
                      child: Icon(_icon(n.type), color: _color(n.type), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(n.title,
                                    style: AppTextStyles.heading.copyWith(fontSize: 14)),
                              ),
                              if (!n.read)
                                Container(
                                  width: 8, height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.cyan, shape: BoxShape.circle),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(n.body,
                              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 13)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(AppFormatters.relative(n.createdAt),
                                  style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 11)),
                              const Spacer(),
                              if (n.actionLabel != null)
                                TextButton(
                                  onPressed: () {},
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 28),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(n.actionLabel!.toUpperCase()),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideX(begin: 0.05, duration: 220.ms);
            },
          );
        },
      ),
    );
  }

  Color _color(NotificationType t) {
    switch (t) {
      case NotificationType.tournament:
        return AppColors.neonPurple;
      case NotificationType.social:
        return AppColors.electricBlue;
      case NotificationType.challenge:
        return AppColors.success;
      case NotificationType.system:
        return AppColors.warning;
      case NotificationType.info:
        return AppColors.cyan;
    }
  }

  IconData _icon(NotificationType t) {
    switch (t) {
      case NotificationType.tournament:
        return Icons.emoji_events_outlined;
      case NotificationType.social:
        return Icons.groups_2_outlined;
      case NotificationType.challenge:
        return Icons.bolt;
      case NotificationType.system:
        return Icons.info_outline;
      case NotificationType.info:
        return Icons.notifications_outlined;
    }
  }
}
