import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/neon_button.dart';
import '../../core/widgets/neon_card.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models/community_post.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';

/// Gaming Community tab — feed with composer, likes, comments, report/block.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  late Future<List<CommunityPost>> _load;
  final _composer = TextEditingController();
  String? _pickedPath;

  @override
  void initState() {
    super.initState();
    _load = context.read<FirestoreService>().getPosts();
  }

  Future<void> _refresh() async {
    setState(() => _load = context.read<FirestoreService>().getPosts());
    await _load;
  }

  Future<void> _pickImage() async {
    final path = await context.read<StorageService>().pickImage();
    if (path != null) setState(() => _pickedPath = path);
  }

  Future<void> _post() async {
    final user = context.read<AuthService>().currentUser;
    if (user == null) return;
    if (_composer.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Write something first.')));
      return;
    }
    LoadingOverlay.show(context, message: 'Posting…');
    try {
      await context.read<FirestoreService>().createPost(
            author: user,
            content: _composer.text.trim(),
            imageUrl: _pickedPath ?? '',
            tags: const [],
          );
      _composer.clear();
      setState(() => _pickedPath = null);
      await _refresh();
    } finally {
      LoadingOverlay.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fs = context.watch<FirestoreService>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Community')),
      body: RefreshIndicator(
        color: AppColors.cyan,
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _composer(fs),
            const SizedBox(height: 16),
            FutureBuilder<List<CommunityPost>>(
              future: _load,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(
                        child: CircularProgressIndicator(color: AppColors.cyan)),
                  );
                }
                if (snap.hasError || snap.data == null) {
                  return const EmptyState(message: 'Could not load the feed.');
                }
                final posts = snap.data!;
                if (posts.isEmpty) {
                  return const EmptyState(
                      message: 'No posts yet. Be the first to share!');
                }
                return Column(
                  children: posts.map(_postCard).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _composer(FirestoreService fs) {
    final user = context.read<AuthService>().currentUser;
    return NeonCard(
      accent: AppColors.neonPurple,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user != null)
            Row(
              children: [
                GamerAvatar(name: user.gamerTag, imageUrl: user.avatarUrl, radius: 20),
                const SizedBox(width: 10),
                Text('Share as @${user.gamerTag}',
                    style: AppTextStyles.label.copyWith(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _composer,
            maxLines: 3,
            minLines: 1,
            style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Share your clutch, clip or call-to-arms…',
              border: InputBorder.none,
              filled: true,
              fillColor: AppColors.surfaceAlt,
            ),
          ),
          if (_pickedPath != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(_pickedPath!),
                  height: 160, width: double.infinity, fit: BoxFit.cover),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton.outlined(
                onPressed: _pickImage,
                icon: const Icon(Icons.image_outlined, color: AppColors.cyan),
              ),
              const Spacer(),
              NeonButton(
                label: 'Post',
                icon: Icons.send,
                height: 40,
                onPressed: _post,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _postCard(CommunityPost p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: NeonCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GamerAvatar(name: p.author.gamerTag, imageUrl: p.author.avatarUrl, radius: 22, online: p.author.isOnline),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(p.author.gamerTag, style: AppTextStyles.label.copyWith(fontSize: 14)),
                          if (p.author.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified, size: 14, color: AppColors.cyan),
                          ],
                        ],
                      ),
                      Text(AppFormatters.relative(p.createdAt),
                          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 11)),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz, color: AppColors.textMuted),
                  color: AppColors.surface,
                  onSelected: (v) => _onMenu(v, p),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'report', child: Text('Report post')),
                    PopupMenuItem(value: 'block', child: Text('Block author')),
                    PopupMenuItem(value: 'share', child: Text('Share')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (p.hiddenByModeration)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.visibility_off, color: AppColors.danger, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text('This post is hidden pending review.',
                          style: TextStyle(color: AppColors.danger, fontSize: 12)),
                    ),
                  ],
                ),
              )
            else ...[
              Text(p.content, style: AppTextStyles.body.copyWith(fontSize: 14)),
              if (p.imageUrl.isNotEmpty &&
                  File(p.imageUrl).existsSync()) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(p.imageUrl),
                      height: 200, width: double.infinity, fit: BoxFit.cover),
                ),
              ],
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                _action(
                  icon: p.likedByMe ? Icons.favorite : Icons.favorite_border,
                  color: p.likedByMe ? AppColors.magenta : AppColors.textMuted,
                  label: AppFormatters.compact(p.likes),
                  onTap: () =>
                      context.read<FirestoreService>().toggleLike(p).then((_) => _refresh()),
                ),
                const SizedBox(width: 18),
                _action(
                  icon: Icons.chat_bubble_outline,
                  color: AppColors.cyan,
                  label: '${p.comments.length}',
                  onTap: () => _showComments(p),
                ),
                const Spacer(),
                AccentTag(label: p.author.mainGame, color: AppColors.electricBlue),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.04, duration: 260.ms);
  }

  Widget _action(
      {required IconData icon,
      required Color color,
      required String label,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 4),
            Text(label,
                style: AppTextStyles.label.copyWith(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _onMenu(String v, CommunityPost p) {
    final fs = context.read<FirestoreService>();
    if (v == 'report') {
      fs.reportPost(p).then((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Reported. Our moderation team will review it.')));
        _refresh();
      });
    } else if (v == 'block') {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Blocked @${p.author.gamerTag}')));
    } else if (v == 'share') {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Share requires a backend share endpoint.')));
    }
  }

  void _showComments(CommunityPost p) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (context, setS) {
          return Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4, margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(color: AppColors.cardBorder, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                Text('Comments', style: AppTextStyles.heading.copyWith(fontSize: 16)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: p.comments.isEmpty
                      ? const Center(
                          child: Text('No comments yet. Start the conversation!',
                              style: TextStyle(color: AppColors.textMuted)))
                      : ListView(
                          children: p.comments
                              .map((c) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: GamerAvatar(name: c.author.gamerTag, radius: 18),
                                    title: Text(c.author.gamerTag,
                                        style: AppTextStyles.label.copyWith(fontSize: 13)),
                                    subtitle: Text(c.content,
                                        style: AppTextStyles.body.copyWith(fontSize: 13)),
                                    trailing: Text(AppFormatters.relative(c.createdAt),
                                        style: AppTextStyles.caption.copyWith(fontSize: 10, color: AppColors.textMuted)),
                                  ))
                              .toList(),
                        ),
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        decoration: const InputDecoration(hintText: 'Add a comment…'),
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        if (controller.text.trim().isEmpty) return;
                        final user = context.read<AuthService>().currentUser!;
                        await context.read<FirestoreService>().addComment(
                              p,
                              Comment(
                                id: 'c_${DateTime.now().millisecondsSinceEpoch}',
                                author: user,
                                content: controller.text.trim(),
                                createdAt: DateTime.now(),
                              ),
                            );
                        controller.clear();
                        Navigator.pop(context);
                        _refresh();
                      },
                      icon: const Icon(Icons.send, color: AppColors.cyan),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
