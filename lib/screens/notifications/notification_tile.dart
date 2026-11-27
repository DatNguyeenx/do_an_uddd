import 'package:flutter/material.dart';

import '../../models/app_notification.dart';
import '../../theme/app_theme.dart';
import 'notifications_page.dart';

/// Một dòng thông báo; chưa đọc thì nền nhấn và tiêu đề đậm.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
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
    final palette = context.palette;
    final text = context.text;
    final n = notification;
    final hidden = n.type == NotificationType.contentHidden;
    return Material(
      color: n.read
          ? palette.surface
          : palette.primaryContainer.withValues(alpha: 0.45),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.xs,
          AppSpace.xs,
          AppSpace.xs,
        ),
        leading: CircleAvatar(
          backgroundColor: hidden
              ? palette.dangerContainer
              : palette.primaryContainer,
          child: Icon(
            _icon,
            size: 20,
            color: hidden ? palette.danger : palette.onPrimaryContainer,
          ),
        ),
        title: Text(
          n.title,
          style: text.bodyLarge!.copyWith(
            fontWeight: n.read ? FontWeight.w500 : FontWeight.w700,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (n.message.isNotEmpty)
              Text(n.message, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(
              timeAgo(n.createdAt),
              style: text.labelSmall!.copyWith(color: palette.textMuted),
            ),
          ],
        ),
        trailing: IconButton(
          tooltip: 'Xoá thông báo',
          onPressed: onDelete,
          icon: const Icon(Icons.close_rounded, size: 20),
        ),
      ),
    );
  }
}
