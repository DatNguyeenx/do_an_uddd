import '../services/remote_store.dart';

enum NotificationType {
  commentReply('comment_reply'),
  postLike('post_like'),
  commentLike('comment_like'),
  contentHidden('content_hidden');

  const NotificationType(this.key);

  final String key;

  static NotificationType? fromKey(Object? key) {
    for (final t in values) {
      if (t.key == key) return t;
    }
    return null;
  }
}

enum NotificationTarget {
  post,
  place,
  comment;

  static NotificationTarget fromName(Object? name) =>
      values.firstWhere((t) => t.name == name, orElse: () => post);
}

/// Thông báo trong app, lưu ở `users/{uid}/notifications/{id}`.
///
/// Với [NotificationTarget.comment], [postId] là bài viết chứa bình luận.
class AppNotification {
  AppNotification({
    required this.id,
    required this.type,
    required this.actorId,
    required this.actorName,
    required this.targetType,
    required this.targetId,
    this.postId,
    this.message = '',
    this.read = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final NotificationType type;
  final String actorId;
  final String actorName;
  final NotificationTarget targetType;
  final String targetId;
  final String? postId;
  final String message;
  bool read;
  final DateTime createdAt;

  String get title => switch (type) {
        NotificationType.commentReply =>
          '$actorName đã trả lời bình luận của bạn',
        NotificationType.postLike => '$actorName đã thích bài viết của bạn',
        NotificationType.commentLike =>
          '$actorName đã thích bình luận của bạn',
        NotificationType.contentHidden => switch (targetType) {
            NotificationTarget.place => 'Đánh giá của bạn đã bị ẩn',
            NotificationTarget.comment => 'Bình luận của bạn đã bị ẩn',
            NotificationTarget.post => 'Bài viết của bạn đã bị ẩn',
          },
      };

  Map<String, dynamic> toMap() => {
        'type': type.key,
        'actorId': actorId,
        'actorName': actorName,
        'targetType': targetType.name,
        'targetId': targetId,
        'postId': postId,
        'message': message,
        'read': read,
        'createdAt': createdAt,
      };

  static AppNotification? fromMap(Map<String, dynamic> m) {
    final type = NotificationType.fromKey(m['type']);
    if (type == null) return null;
    return AppNotification(
      id: '${m['id']}',
      type: type,
      actorId: '${m['actorId'] ?? ''}',
      actorName: '${m['actorName'] ?? ''}',
      targetType: NotificationTarget.fromName(m['targetType']),
      targetId: '${m['targetId'] ?? ''}',
      postId: m['postId'] as String?,
      message: '${m['message'] ?? ''}',
      read: m['read'] == true,
      createdAt: readDate(m['createdAt']),
    );
  }
}
