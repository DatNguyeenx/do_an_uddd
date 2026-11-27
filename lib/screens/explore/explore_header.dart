import 'package:flutter/material.dart';

import '../../services/admin_stats.dart';
import '../../theme/app_theme.dart';
import '../../widgets/notification_bell.dart';

/// Logo, chuông thông báo, câu chào theo giờ và câu hỏi mở đầu.
class ExploreHeader extends StatelessWidget {
  const ExploreHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: palette.primary,
                borderRadius: AppRadius.smAll,
              ),
              child: Icon(
                Icons.explore_rounded,
                size: 20,
                color: palette.onPrimary,
              ),
            ),
            const Gap(AppSpace.sm),
            Expanded(
              child: Text(
                'Việt Đi',
                style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const NotificationBell(),
          ],
        ),
        const Gap(AppSpace.sm),
        Text(
          adminGreeting(DateTime.now()),
          style: text.bodySmall!.copyWith(color: palette.textSecondary),
        ),
        Text('Hôm nay mình đi đâu?', style: text.displaySmall),
      ],
    );
  }
}

/// Hàng 3 ô có nhãn ngay dưới ô tìm: Gần tôi, Bản đồ, Check-in.
class ExploreQuickActions extends StatelessWidget {
  const ExploreQuickActions({
    super.key,
    required this.nearMeSelected,
    required this.locating,
    required this.onNearMe,
    required this.onMap,
    required this.onCheckIn,
  });

  final bool nearMeSelected;
  final bool locating;
  final VoidCallback? onNearMe;
  final VoidCallback onMap;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: QuickActionTile(
            icon: Icons.near_me_rounded,
            label: 'Gần tôi',
            selected: nearMeSelected,
            isToggle: true,
            busy: locating,
            onTap: onNearMe,
          ),
        ),
        const Gap(AppSpace.sm),
        Expanded(
          child: QuickActionTile(
            icon: Icons.map_rounded,
            label: 'Bản đồ',
            onTap: onMap,
          ),
        ),
        const Gap(AppSpace.sm),
        Expanded(
          child: QuickActionTile(
            icon: Icons.add_location_alt_rounded,
            label: 'Check-in',
            onTap: onCheckIn,
          ),
        ),
      ],
    ),
  );
}

/// Một ô trong [ExploreQuickActions]: icon trong khung nhỏ và nhãn bên dưới.
/// Không đặt chiều cao cứng để chữ to vẫn hiện đủ.
class QuickActionTile extends StatelessWidget {
  const QuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.isToggle = false,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool selected;

  /// Ô bật/tắt (Gần tôi): trình đọc màn hình đọc thêm trạng thái bật/tắt.
  final bool isToggle;

  /// Đang chờ kết quả (vd. lấy vị trí): thay icon bằng vòng xoay.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = RoundedRectangleBorder(
      borderRadius: AppRadius.lgAll,
      side: BorderSide(
        color: selected ? palette.primary : palette.border,
        width: selected ? 1.5 : 1,
      ),
    );
    return Semantics(
      button: true,
      toggled: isToggle ? selected : null,
      child: Material(
        color: selected ? palette.primaryContainer : palette.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? palette.surface
                        : palette.primaryContainer,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(icon, size: 22, color: palette.primary),
                ),
                const Gap(AppSpace.sm),
                Text(
                  label,
                  style: context.text.labelLarge!.copyWith(
                    color: selected
                        ? palette.onPrimaryContainer
                        : palette.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
