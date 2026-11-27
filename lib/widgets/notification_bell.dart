import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/notification_provider.dart';
import '../screens/notifications/notifications_page.dart';

/// Nút chuông kèm số thông báo chưa đọc; khách không thấy nút này.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<NotificationProvider>();
    if (notifications.userId == null) return const SizedBox.shrink();
    final count = notifications.unreadCount;
    return IconButton(
      tooltip: 'Thông báo',
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NotificationsPage()),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: Icon(
          count > 0
              ? Icons.notifications_rounded
              : Icons.notifications_none_rounded,
          color: color,
        ),
      ),
    );
  }
}
