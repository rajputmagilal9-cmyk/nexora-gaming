/// An in-app notification shown on the Notifications screen.
class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.read = false,
    this.actionLabel,
    this.payloadId,
  });

  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool read;
  final String? actionLabel;
  final String? payloadId;

  factory AppNotification.fromMap(Map<String, dynamic> m, {String? id}) =>
      AppNotification(
        id: id ?? (m['id'] as String?) ?? '',
        title: (m['title'] as String?) ?? '',
        body: (m['body'] as String?) ?? '',
        type: NotificationType.values.firstWhere(
          (t) => t.name == (m['type'] as String?),
          orElse: () => NotificationType.info,
        ),
        createdAt: (m['createdAt'] is int)
            ? DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int)
            : DateTime.now(),
        read: (m['read'] as bool?) ?? false,
        actionLabel: m['actionLabel'] as String?,
        payloadId: m['payloadId'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.name,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'read': read,
        'actionLabel': actionLabel,
        'payloadId': payloadId,
      };

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        createdAt: createdAt,
        read: read ?? this.read,
        actionLabel: actionLabel,
        payloadId: payloadId,
      );
}

enum NotificationType {
  tournament,
  social,
  system,
  challenge,
  info,
}
