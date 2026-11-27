import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/app_notification.dart';
import '../../provider/notification_provider.dart';
import '../../utils/text_utils.dart';
import '../places_pages.dart';
import '../posts/post_detail_page.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  void _open(BuildContext context, AppNotification n) {
    context.read<NotificationProvider>().markRead(n.id);
    final Widget page = switch (n.targetType) {
      NotificationTarget.place => PlaceDetailPage(placeId: n.targetId),
      NotificationTarget.post => PostDetailPage(postId: n.targetId),
      NotificationTarget.comment => PostDetailPage(postId: n.postId ?? ''),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<NotificationProvider>();
    final items = notifications.items;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Thông báo')),
      body: items.isEmpty
          ? const _EmptyState()
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: items.length + 1,
              separatorBuilder: (_, i) =>
                  i == 0 ? const SizedBox.shrink() : const Divider(height: 1),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: notifications.unreadCount == 0
                            ? null
                            : notifications.markAllRead,
                        icon: const Icon(Icons.done_all),
                        label: const Text('Đánh dấu đã đọc tất cả'),
                      ),
                    ),
                  );
                }
                final n = items[i - 1];
                return _NotificationTile(
                  notification: n,
                  onTap: () => _open(context, n),
                  onDelete: () => notifications.delete(n.id),
                );
              },
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  IconData get _icon => switch (notification.type) {
        NotificationType.commentReply => Icons.reply_rounded,
        NotificationType.postLike => Icons.favorite_rounded,
        NotificationType.commentLike => Icons.thumb_up_alt_rounded,
        NotificationType.contentHidden => Icons.visibility_off_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final n = notification;
    return Material(
      color: n.read ? AppColors.surface : AppColors.accent.withValues(alpha: 0.35),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        leading: CircleAvatar(
          backgroundColor: n.type == NotificationType.contentHidden
              ? AppColors.danger.withValues(alpha: 0.12)
              : AppColors.accent,
          child: Icon(
            _icon,
            color: n.type == NotificationType.contentHidden
                ? AppColors.danger
                : AppColors.primary,
            size: 20,
          ),
        ),
        title: Text(
          n.title,
          style: TextStyle(
            fontWeight: n.read ? FontWeight.w500 : FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (n.message.isNotEmpty)
              Text(
                n.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              timeAgo(n.createdAt),
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
        trailing: IconButton(
          tooltip: 'Xoá thông báo',
          onPressed: onDelete,
          icon: const Icon(Icons.close, size: 20),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.notifications_none_rounded,
                  size: 56, color: AppColors.textMuted),
              SizedBox(height: 12),
              Text(
                'Chưa có thông báo nào',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
}

String timeAgo(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return 'Vừa xong';
  if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
  if (diff.inDays < 1) return '${diff.inHours} giờ trước';
  if (diff.inDays < 7) return '${diff.inDays} ngày trước';
  return formatDate(time);
}
