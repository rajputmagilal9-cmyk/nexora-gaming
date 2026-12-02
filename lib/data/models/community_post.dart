import 'gamer_profile.dart';

/// A community feed post (text + optional image). Supports likes, comments
/// and a basic content-moderation flag.
class CommunityPost {
  CommunityPost({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
    this.imageUrl = '',
    this.likes = 0,
    this.comments = const [],
    this.tags = const [],
    this.likedByMe = false,
    this.reported = false,
    this.hiddenByModeration = false,
  });

  final String id;
  final GamerProfile author;
  final String content;
  final DateTime createdAt;
  final String imageUrl;
  final int likes;
  final List<Comment> comments;
  final List<String> tags;
  final bool likedByMe;
  final bool reported;
  final bool hiddenByModeration;

  factory CommunityPost.fromMap(Map<String, dynamic> m, {String? id}) {
    return CommunityPost(
      id: id ?? (m['id'] as String?) ?? '',
      author: GamerProfile.fromMap(
        (m['author'] ?? const {}) as Map<String, dynamic>,
      ),
      content: (m['content'] as String?) ?? '',
      createdAt: (m['createdAt'] is int)
          ? DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int)
          : DateTime.now(),
      imageUrl: (m['imageUrl'] as String?) ?? '',
      likes: (m['likes'] as num?)?.toInt() ?? 0,
      comments: ((m['comments'] ?? const []) as List)
          .map((e) => Comment.fromMap(e as Map<String, dynamic>))
          .toList(),
      tags: ((m['tags'] ?? const []) as List).cast<String>(),
      likedByMe: (m['likedByMe'] as bool?) ?? false,
      reported: (m['reported'] as bool?) ?? false,
      hiddenByModeration: (m['hiddenByModeration'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'authorId': author.id,
        'content': content,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'imageUrl': imageUrl,
        'likes': likes,
        'comments': comments.map((c) => c.toMap()).toList(),
        'tags': tags,
        'likedByMe': likedByMe,
        'reported': reported,
        'hiddenByModeration': hiddenByModeration,
      };

  CommunityPost copyWith({
    int? likes,
    List<Comment>? comments,
    bool? likedByMe,
    bool? reported,
    bool? hiddenByModeration,
  }) =>
      CommunityPost(
        id: id,
        author: author,
        content: content,
        createdAt: createdAt,
        imageUrl: imageUrl,
        likes: likes ?? this.likes,
        comments: comments ?? this.comments,
        tags: tags,
        likedByMe: likedByMe ?? this.likedByMe,
        reported: reported ?? this.reported,
        hiddenByModeration:
            hiddenByModeration ?? this.hiddenByModeration,
      );
}

class Comment {
  Comment({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final GamerProfile author;
  final String content;
  final DateTime createdAt;

  factory Comment.fromMap(Map<String, dynamic> m) => Comment(
        id: (m['id'] as String?) ?? '',
        author: GamerProfile.fromMap(
          (m['author'] ?? const {}) as Map<String, dynamic>,
        ),
        content: (m['content'] as String?) ?? '',
        createdAt: (m['createdAt'] is int)
            ? DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int)
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'authorId': author.id,
        'content': content,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };
}
