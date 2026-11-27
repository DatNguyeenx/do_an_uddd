import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_notification.dart';
import '../../provider/notification_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/text_utils.dart';
import '../../widgets/empty_state.dart';
import '../places_pages.dart';
import '../posts/post_detail_page.dart';
import 'notification_tile.dart';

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
      appBar: AppBar(title: const Text('Thông báo')),
      body: items.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(AppSpace.lg),
              child: Align(
                alignment: Alignment.topCenter,
                child: EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'Chưa có thông báo nào',
                  message: 'Khi có người thích hoặc trả lời bài của bạn, thông báo sẽ hiện ở đây.',
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: AppSpace.xl),
              itemCount: items.length + 1,
              separatorBuilder: (_, i) =>
                  i == 0 ? const SizedBox.shrink() : const Divider(),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.sm,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: notifications.unreadCount == 0
                            ? null
                            : notifications.markAllRead,
                        icon: const Icon(Icons.done_all_rounded),
                        label: const Text('Đánh dấu đã đọc tất cả'),
                      ),
                    ),
                  );
                }
                final n = items[i - 1];
                return NotificationTile(
                  notification: n,
                  onTap: () => _open(context, n),
                  onDelete: () => notifications.delete(n.id),
                );
              },
            ),
    );
  }
}

/// "Vừa xong", "5 phút trước"… quá 7 ngày thì hiện ngày `dd/MM/yyyy`.
String timeAgo(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return 'Vừa xong';
  if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
  if (diff.inDays < 1) return '${diff.inHours} giờ trước';
  if (diff.inDays < 7) return '${diff.inDays} ngày trước';
  return formatDate(time);
}
